{...}: {
  config = {
    users = {
      users.uuidd = {
        group = "uuidd";
        isSystemUser = true;
      };
      groups.uuidd = {
        members = ["root" "tomas"];
      };
    };

    systemd.tmpfiles.rules = ["d /var/lib/libuuid 0777 uuidd uuidd -"];
  };
}
