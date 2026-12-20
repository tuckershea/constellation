{
  config,
  lib,
  ...
}:
{
  environment.persistence."/persist".files = lib.concatMap (key: [
    key.path
    "${key.path}.pub"
  ]) config.services.openssh.hostKeys;
}
