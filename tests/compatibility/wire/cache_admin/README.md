# Cache administration wire fixtures

These fixtures pin RegionRequest fields 26 and 27 on the local cache protocol
based on greptime-proto d5ada1e. The warmup request carries two region IDs and
a half-open interval with nanosecond precision. The clear request targets memory.
A newer datanode still accepts the earlier requests. Upgrade datanodes before
frontends that send the new operations.

Regenerate with PROTO_ROOT pointing at the updated proto directory.

```sh
echo 'warmup_table { region_ids: 4398046511105 region_ids: 4398046511106 time_range { start: -1 end: 123456789 } }' | protoc -I "$PROTO_ROOT" --encode=greptime.v1.region.RegionRequest greptime/v1/region/server.proto >warmup_table.pb
echo 'clear_cache { cache_name: "memory" }' | protoc -I "$PROTO_ROOT" --encode=greptime.v1.region.RegionRequest greptime/v1/region/server.proto >clear_cache.pb
cargo nextest run -p store-api test_cache_admin_wire
```
