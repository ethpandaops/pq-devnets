#!/usr/bin/env python3
import json
import os
import shutil
import sys


def main():
    source, destination, ranges_file = sys.argv[1:4]
    with open(ranges_file) as f:
        ranges = json.load(f)
    by_index = {}
    keys_dir = os.path.join(source, "keys")
    for name in os.listdir(keys_dir):
        keystore = os.path.join(keys_dir, name, "voting-keystore.json")
        with open(keystore) as f:
            data = json.load(f)
        if data.get("version") != 5 or data.get("scheme") != "leanxmss":
            raise SystemExit(f"{keystore} is not an ERC-8519 leanxmss keystore")
        index = int(data["path"].rsplit("/", 1)[1])
        if index in by_index:
            raise SystemExit(f"validator index {index} appears twice")
        by_index[index] = name
    for host, r in ranges.items():
        start, end = int(r["start"]), int(r["end"])
        marker = f"{start}-{end}"
        host_dir = os.path.join(destination, host)
        marker_file = os.path.join(host_dir, ".keyrange")
        if os.path.exists(marker_file) and open(marker_file).read() == marker and os.path.isdir(os.path.join(host_dir, "keys")):
            continue
        missing = [i for i in range(start, end) if i not in by_index]
        if missing:
            raise SystemExit(f"{host}: no keystore for validator indices {missing[:5]}")
        temporary = host_dir + ".tmp"
        shutil.rmtree(temporary, ignore_errors=True)
        for sub in ("keys", "secrets", "teku-keys", "teku-secrets", "nimbus-keys"):
            os.makedirs(os.path.join(temporary, sub))
        for i in range(start, end):
            name = by_index[i]
            keystore = os.path.join(keys_dir, name, "voting-keystore.json")
            secret = os.path.join(source, "secrets", name)
            os.makedirs(os.path.join(temporary, "keys", name))
            shutil.copyfile(keystore, os.path.join(temporary, "keys", name, "voting-keystore.json"))
            shutil.copyfile(secret, os.path.join(temporary, "secrets", name))
            shutil.copyfile(keystore, os.path.join(temporary, "teku-keys", name + ".json"))
            shutil.copyfile(secret, os.path.join(temporary, "teku-secrets", name + ".txt"))
            os.makedirs(os.path.join(temporary, "nimbus-keys", name))
            shutil.copyfile(keystore, os.path.join(temporary, "nimbus-keys", name, "keystore.json"))
        with open(os.path.join(temporary, ".keyrange"), "w") as f:
            f.write(marker)
        shutil.rmtree(host_dir, ignore_errors=True)
        os.replace(temporary, host_dir)
        print(f"{host}: {end - start} keystores")


if __name__ == "__main__":
    main()
