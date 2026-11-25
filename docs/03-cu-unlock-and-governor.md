# 3. 40-CU unlock and GPU governor

## 40/40 compute units

The BC-250 ships with 24 of 40 CUs enabled. [`bc250-cu-live-manager`](../system/usr-local/bin/bc250-cu-live-manager) (from [duggasco/bc250-40cu-unlock](https://github.com/duggasco/bc250-40cu-unlock)) uses `umr` to write the SPI dispatch masks at boot, so all 40 CUs get work. Community page: [system/40cu-unlock](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/system/40cu-unlock.md).

- Config: [`system/etc/bc250-cu-live-manager.conf`](../system/etc/bc250-cu-live-manager.conf), masks `0x1f,0x1f,0x1f,0x1f` (5 WGPs = 10 CUs per shader array × 4).
- Service: `bc250-cu-live-manager.service`.
- Check: `sudo bc250-cu-live-manager status`. It should end with **`CUs active & routed : 40/40`** (full table in [`overclock/logs/bc250-oc-ab.log`](../overclock/logs/bc250-oc-ab.log)).

amdgpu still reports `active_cu_number=24`, because the driver only knows the factory map. The extra CUs show as `S+` (SPI-routed) in the table; that's expected.

## GPU governor

`cyan-skillfish-governor-smu` changes GPU clock and voltage with load (stock is a fixed clock). Community page: [system/governor](https://github.com/elektricM/amd-bc250-docs/blob/main/docs/system/governor.md).

- Config: [`system/etc/cyan-skillfish-governor-smu/config.toml`](../system/etc/cyan-skillfish-governor-smu/config.toml)
  - range **1000–1850 MHz**, SMU set method, throttle at 85 °C (recovery 75 °C)
  - voltage curve ("safe points") from 500 MHz @ 700 mV up to 2000 MHz @ 960 mV
  - higher points (to 2400 MHz) are in the file but commented out
- Service drop-in: [`90-bc250-control-center-upstream.conf`](../system/etc/systemd/system/cyan-skillfish-governor-smu.service.d/90-bc250-control-center-upstream.conf) makes systemd run the `/usr/local` build that Control Center manages.
