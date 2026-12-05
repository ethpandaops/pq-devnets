########################################################################################
#                                    NODE DEFINITIONS
#
# Define your fleet as a list of node entries. Each entry supports:
#
#   Required:
#     - name            : Node type (e.g., "lighthouse-geth-super", "bootnode")
#     - count           : Number of instances
#     - cloud           : "digitalocean" or "hetzner"
#
#   Optional:
#     - validator_start : First validator index (default: 0)
#     - validator_end   : Last validator index (default: 0)
#     - size            : Instance size override (provider-specific)
#     - region          : Region override (digitalocean) or location (hetzner)
#     - supernode       : Force supernode=true/false (auto-detected from name)
#     - builder_start   : First builder index (buildoor nodes only). Exposes a
#                         builder_index=N server tag and inventory var per instance.
#
# Examples:
#   { name = "bootnode", count = 1, cloud = "digitalocean" }
#   { name = "lighthouse-geth-super", count = 2, cloud = "hetzner", validator_start = 0, validator_end = 200 }
#   { name = "mev-relay", count = 1, cloud = "hetzner", size = "ccx53" }
#
########################################################################################

variable "nodes" {
  description = "List of node definitions for the devnet"
  default = [
    { name = "bootnode", count = 1, cloud = "digitalocean" },
    { name = "lighthouse-geth", count = 49, cloud = "digitalocean", validator_start = 0, validator_end = 24500 },
    { name = "lighthouse-geth", count = 1, cloud = "digitalocean", validator_start = 24500, validator_end = 24916 },
    { name = "prysm-geth", count = 30, cloud = "digitalocean", validator_start = 24916, validator_end = 39916 },
    { name = "nimbus-geth", count = 11, cloud = "digitalocean", validator_start = 39916, validator_end = 45416 },
    { name = "teku-geth", count = 7, cloud = "digitalocean", validator_start = 45416, validator_end = 48916 },
    { name = "lodestar-geth", count = 7, cloud = "digitalocean", validator_start = 48916, validator_end = 52416 },
    { name = "grandine-geth", count = 6, cloud = "digitalocean", validator_start = 52416, validator_end = 55416 },
    { name = "ethlambda-geth", count = 8, cloud = "digitalocean", validator_start = 55416, validator_end = 59416 },
    { name = "silver-geth", count = 8, cloud = "digitalocean", validator_start = 59416, validator_end = 63416 },
    { name = "lighthouse-geth", count = 7, cloud = "digitalocean", validator_start = 63416, validator_end = 63864, size = "s-8vcpu-16gb" },
    { name = "prysm-geth", count = 4, cloud = "digitalocean", validator_start = 63864, validator_end = 64120, size = "s-8vcpu-16gb" },
    { name = "nimbus-geth", count = 9, cloud = "digitalocean", validator_start = 64120, validator_end = 64696, size = "s-8vcpu-16gb" },
    { name = "teku-geth", count = 2, cloud = "digitalocean", validator_start = 64696, validator_end = 64824, size = "s-8vcpu-16gb" },
    { name = "lodestar-geth", count = 2, cloud = "digitalocean", validator_start = 64824, validator_end = 64952, size = "s-8vcpu-16gb" },
    { name = "grandine-geth", count = 2, cloud = "digitalocean", validator_start = 64952, validator_end = 65080, size = "s-8vcpu-16gb" },
    { name = "ethlambda-geth", count = 2, cloud = "digitalocean", validator_start = 65080, validator_end = 65208, size = "s-8vcpu-16gb" },
    { name = "silver-geth", count = 2, cloud = "digitalocean", validator_start = 65208, validator_end = 65336, size = "s-8vcpu-16gb" },
    { name = "lighthouse-geth", count = 9, cloud = "digitalocean", validator_start = 65336, validator_end = 65408, size = "s-4vcpu-8gb" },
    { name = "prysm-geth", count = 6, cloud = "digitalocean", validator_start = 65408, validator_end = 65456, size = "s-4vcpu-8gb" },
    { name = "nimbus-geth", count = 1, cloud = "digitalocean", validator_start = 65456, validator_end = 65464, size = "s-4vcpu-8gb" },
    { name = "teku-geth", count = 4, cloud = "digitalocean", validator_start = 65464, validator_end = 65496, size = "s-4vcpu-8gb" },
    { name = "lodestar-geth", count = 2, cloud = "digitalocean", validator_start = 65496, validator_end = 65512, size = "s-4vcpu-8gb" },
    { name = "grandine-geth", count = 1, cloud = "digitalocean", validator_start = 65512, validator_end = 65520, size = "s-4vcpu-8gb" },
    { name = "ethlambda-geth", count = 1, cloud = "digitalocean", validator_start = 65520, validator_end = 65528, size = "s-4vcpu-8gb" },
    { name = "silver-geth", count = 1, cloud = "digitalocean", validator_start = 65528, validator_end = 65536, size = "s-4vcpu-8gb" },
    { name = "lighthouse-geth-observe", count = 1, cloud = "digitalocean", supernode = true },
    { name = "prysm-geth-observe", count = 1, cloud = "digitalocean", supernode = true },
  ]

  validation {
    condition = alltrue([
      for n in var.nodes :
      try(n.validator_start, 0) >= 0 && try(n.validator_start, 0) <= try(n.validator_end, 0)
    ])
    error_message = "Each node must satisfy 0 <= validator_start <= validator_end. Omit both fields (or set both to 0) for nodes without validators."
  }

  validation {
    condition = alltrue(flatten([
      for i, a in var.nodes : [
        for j, b in var.nodes :
        i >= j ||
        try(a.validator_end, 0) == 0 ||
        try(b.validator_end, 0) == 0 ||
        try(a.validator_end, 0) <= try(b.validator_start, 0) ||
        try(b.validator_end, 0) <= try(a.validator_start, 0)
      ]
    ]))
    error_message = "Validator ranges overlap between nodes. Each [validator_start, validator_end) interval must be disjoint from every other node's interval."
  }
}

