# Genesis low-spec performance target

Target: Intel i5-8250U, Intel UHD 620, 8 GiB RAM, mechanical HDD.

- Keep original MacShell and its shaders. Do not replace the shell or disable security mechanisms.
- Use Fedora zram defaults with an experimental override: at most half RAM, capped at 4096 MiB, LZ4. This is a maximum logical swap capacity, not preallocated physical RAM.
- No physical swap creation, automatic disk partitioning, or host changes during live tests.
- Prefer reduced compositor blur cost and upstream low-power options as an opt-in profile after validating their actual settings.
- Boot animation is optional and must not block session startup indefinitely. Authorized artwork only; no bundled third-party animation without distribution permission.
- Measure cold boot, idle memory, swap usage, compositor responsiveness and application start time. Virtual machine results are not physical HDD benchmarks.
- Require repeatable boots, completed first-run transition, stable MacShell, and a validated installer before recommending installation on real hardware.

Status: experimental; no measured physical hardware performance yet.
