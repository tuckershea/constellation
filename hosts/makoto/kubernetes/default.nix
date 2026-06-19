{ pkgs, lib, ... }:
{
  services.k3s = {
    enable = true;
    role = "server";
    clusterInit = true;
    # Move all k8s data (including ephemeral volumes, containerd, etc.) to /backup
    extraFlags = [
      "--cluster-cidr=10.42.0.0/16"
      "--service-cidr=10.43.0.0/16"
      "--data-dir=/backup/k8s-data"
      "--node-ip=100.72.234.120"
      "--flannel-backend=host-gw"
    ];
  };

  boot.kernelModules = [
    "overlay"      # overlayfs snapshotter
    "veth"         # flannel networking
    "vxlan"        # flannel networking
    "br_netfilter" # bridge networking
  ];

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [6443 10250];

  # Keep the standard manifest path pointing at the persistent ZFS dataset.
  systemd.tmpfiles.rules = [
    "d /backup/k8s-data 0755 root root -"
    "d /backup/k8s-storage 0700 root root -"
    "d /var/lib/rancher 0755 root root -"
    "L /var/lib/rancher/k3s - - - - /backup/k8s-data"
  ];

  # Configure local-path provisioner to use /backup/k8s-storage on makoto
  services.k3s.manifests.local-path-config.source = pkgs.writeText "local-path-config.yaml" ''
    apiVersion: v1
    kind: ConfigMap
    metadata:
      name: local-path-config
      namespace: kube-system
    data:
      config.json: |-
        {
          "nodePathMap": [
            {
              "node": "makoto",
              "paths": ["/backup/k8s-storage"]
            },
            {
              "node": "DEFAULT_PATH_FOR_NON_LISTED_NODES",
              "paths": ["/var/lib/rancher/k3s/storage"]
            }
          ]
        }
      setup: |-
        #!/bin/sh
        set -eu
        mkdir -m 0777 -p "$VOL_DIR"
      teardown: |-
        #!/bin/sh
        set -eu
        rm -rf "$VOL_DIR"
      helperPod.yaml: |-
        apiVersion: v1
        kind: Pod
        metadata:
          name: helper-pod
        spec:
          containers:
          - name: helper-pod
            image: busybox
            imagePullPolicy: IfNotPresent
  '';

  services.prometheus.exporters.node.enable = lib.mkForce false;
}
