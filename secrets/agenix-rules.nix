# cd secrets & agenix -r
let
  lanolin = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJrgRlyQlTI4SQmoeT2IPc6o43cG84VrUQldtS3EmI46 jacob@lanolin";
  prism = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILN5HACeH+NgQ2Mwpz2WZcs7cMu17MoY8KV2o1gG33TL jacob@prism.local";

  users = [ lanolin prism ];
in
{
  "lanolin-restic-local-password.age".publicKeys = users;
}
