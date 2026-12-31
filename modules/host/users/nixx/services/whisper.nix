{ self, inputs, ... }:
let
  whisperHost = "127.0.0.1";
  whisperPort = "8178";
  whisperUrl = "http://${whisperHost}:${whisperPort}";
  defaultModelRel = ".local/share/whisper/ggml-small.en.bin";
in
{
  perSystem =
    { pkgs, ... }:
    {
      packages.whisper-dictate = pkgs.writeShellApplication {
        name = "whisper-dictate";
        runtimeInputs = with pkgs; [
          coreutils
          curl
          gnused
          jq
          libnotify
          pipewire
          wtype
        ];
        text = ''
          runtime_dir="''${XDG_RUNTIME_DIR:-/tmp}"
          pid_file="$runtime_dir/whisper-dictate.pid"
          wav_file="$runtime_dir/whisper-dictate.wav"
          server_url="''${WHISPER_SERVER_URL:-${whisperUrl}}"
          model_path="''${WHISPER_MODEL:-$HOME/${defaultModelRel}}"

          notify() {
            local urgency="$1"
            local body="$2"
            notify-send -u "$urgency" -t 2500 \
              -h string:x-canonical-private-synchronous:whisper \
              "Whisper Dictation" "$body" || true
          }

          # Stop active recording, transcribe, and type into focused window
          if [ -f "$pid_file" ]; then
            rec_pid="$(cat "$pid_file" 2>/dev/null || true)"
            rm -f "$pid_file"

            if [ -n "$rec_pid" ] && kill -0 "$rec_pid" 2>/dev/null; then
              trap 'rm -f "$wav_file"' EXIT
              kill -INT "$rec_pid" 2>/dev/null || true
              for _ in $(seq 1 20); do
                kill -0 "$rec_pid" 2>/dev/null || break
                sleep 0.1
              done
              if kill -0 "$rec_pid" 2>/dev/null; then
                kill -TERM "$rec_pid" 2>/dev/null || true
                wait "$rec_pid" 2>/dev/null || true
              fi

              if [ ! -s "$wav_file" ] || [ "$(wc -c < "$wav_file")" -le 44 ]; then
                notify normal "No audio captured."
                exit 0
              fi

              notify low "Transcribing..."
              if ! response="$(curl -sf --max-time 60 \
                -F "file=@$wav_file" \
                -F "response_format=json" \
                -F "temperature=0.0" \
                "$server_url/inference")"; then
                if [ ! -f "$model_path" ]; then
                  notify critical "Model missing. Download: mkdir -p ~/.local/share/whisper && cd ~/.local/share/whisper && whisper-cpp-download-ggml-model small.en"
                else
                  notify critical "whisper-server unreachable at $server_url (check: systemctl --user status whisper-server)"
                fi
                exit 1
              fi

              text="$(printf '%s' "$response" | jq -r '.text // empty' \
                | tr '\r\n' '  ' \
                | sed -E 's/[[:space:]]+/ /g; s/^ //; s/ $//')"

              if [ -z "$text" ] || [ "$text" = "[BLANK_AUDIO]" ]; then
                notify low "No speech detected."
                exit 0
              fi

              # Use -- and a single quoted argument so special characters cannot trigger flags or shell eval
              wtype -- "$text"
              exit 0
            fi
          fi

          # Start a new recording
          if [ ! -f "$model_path" ]; then
            notify critical "Model missing. Run: mkdir -p ~/.local/share/whisper && cd ~/.local/share/whisper && whisper-cpp-download-ggml-model small.en"
            exit 1
          fi

          rm -f "$wav_file"
          pw-record --format=s16 --rate=16000 --channels=1 "$wav_file" >/dev/null 2>&1 &
          rec_pid=$!
          sleep 0.1
          if ! kill -0 "$rec_pid" 2>/dev/null; then
            rm -f "$wav_file"
            notify critical "Failed to start PipeWire recording."
            exit 1
          fi

          printf '%s\n' "$rec_pid" > "$pid_file"
          notify low "Recording... (press Mod+Shift+D to stop)"
        '';
      };
    };

  flake.homeModules.whisper =
    {
      pkgs,
      ...
    }:
    let
      whisperServerStart = pkgs.writeShellApplication {
        name = "whisper-server-start";
        runtimeInputs = [ pkgs.whisper-cpp-vulkan ];
        text = ''
          model_path="''${WHISPER_MODEL:-$HOME/${defaultModelRel}}"
          if [ ! -f "$model_path" ]; then
            echo "Whisper model not found at $model_path" >&2
            echo "Download it with:" >&2
            echo "  mkdir -p ~/.local/share/whisper && cd ~/.local/share/whisper && whisper-cpp-download-ggml-model small.en" >&2
            exit 1
          fi

          exec whisper-server \
            --host ${whisperHost} \
            --port ${whisperPort} \
            --model "$model_path" \
            --language en \
            --inference-path /inference \
            --suppress-nst
        '';
      };
    in
    {
      home.packages = [
        pkgs.whisper-cpp-vulkan
        self.packages.${pkgs.stdenv.hostPlatform.system}.whisper-dictate
      ];

      home.sessionVariables = {
        WHISPER_SERVER_URL = whisperUrl;
      };

      systemd.user.services.whisper-server = {
        Unit = {
          Description = "Local whisper.cpp HTTP inference server (${whisperUrl})";
          After = [ "network.target" ];
          # Avoid crash loops before the user downloads the model file
          ConditionPathExists = "%h/${defaultModelRel}";
        };
        Service = {
          ExecStart = "${whisperServerStart}/bin/whisper-server-start";
          Restart = "on-failure";
          RestartSec = 5;
        };
        Install = {
          WantedBy = [ "default.target" ];
        };
      };
    };
}
