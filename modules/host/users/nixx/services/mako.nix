{ ... }: {
  flake.homeModules.mako =
    { ... }:
    {
      services.mako = {
        enable = true;
        settings = {
          default-timeout = 3000;
          border-radius = 8;
          anchor = "top-right";
          margin = "12";
          padding = "10,14";
        };
      };
    };
}
