{ config, lib, ... }:
{
  sops.secrets.k3s_token = {
    sopsFile = ./k3s_token.+tuffy-use-ora-01.enc;
    format = "binary";
  };

  services.k3s = {
    enable = true;
    role = "agent";
    serverAddr = "https://api.kube.tuckershea.com:6443";

    nodeIP = "100.111.105.94";
    nodeExternalIP = config.services.k3s.nodeIP;
    tokenFile = config.sops.secrets.k3s_token.path;
  };

  # Required kernel modules for k3s (must be loaded at boot due to lockKernelModules)
  boot.kernelModules = [
    # Container runtime
    "overlay"      # overlayfs snapshotter
    "veth"         # flannel networking
    "vxlan"        # flannel networking
    "br_netfilter" # bridge networking

    # Netfilter core
    "nf_conntrack"        # connection tracking
    "nf_conntrack_netlink"
    "nf_nat"              # NAT
    "nf_defrag_ipv4"      # IPv4 defragmentation
    "nf_defrag_ipv6"      # IPv6 defragmentation
    "nf_reject_ipv4"      # IPv4 reject
    "nf_tables"           # nftables backend

    # xtables extensions
    "xt_addrtype"   # address type matching
    "xt_comment"    # comment extension
    "xt_connmark"   # connection mark
    "xt_conntrack"  # connection tracking match
    "xt_limit"      # rate limiting
    "xt_mark"       # mark matching
    "xt_MASQUERADE" # masquerade target
    "xt_multiport"  # multiport matching
    "xt_nat"        # NAT extension
    "xt_nfacct"     # nfacct matching
    "xt_NFLOG"      # NFLOG target
    "xt_physdev"    # physical device matching
    "xt_pkttype"    # packet type matching
    "xt_statistic"  # statistical matching
    "xt_tcpudp"     # TCP/UDP matching

    # iptables targets
    "ipt_REJECT"    # REJECT target
    "ipt_rpfilter"  # reverse path filter
    "iptable_nat"
    "iptable_filter"
    "nft-expr-counter"
  ];

  boot.kernel.sysctl = {
    "net.bridge.bridge-nf-call-iptables" = 1;
    "net.bridge.bridge-nf-call-ip6tables" = 1;
    "net.ipv4.ip_forward" = 1;
  };

  networking.firewall.interfaces = {
    tailscale0.allowedTCPPorts = [10250];
    cni0.allowedTCPPorts = [10250];
  };

  environment.persistence."/big-persist" = {
    directories = [
      "/var/lib/containerd"
      "/var/lib/rancher"
      "/etc/rancher/"
    ];
  };

  services.prometheus.exporters.node.enable = lib.mkForce false;
}
