# Fedora Live source migration

Pagure's last main revision f3ffde6a446f7ff89d8ca3fb2417d9e4115ddd1f is a migration notice, not an appropriate live image base. Fedora's archived project points to https://forge.fedoraproject.org/releng/spin-kickstarts. Preflight now requests the f45 branch from that repository and records the exact checkout. Branch existence, base filename, syntax and release suitability are pending CI confirmation. Do not silently fall back to another Fedora release. Once validated, pin the exact revision and select a minimal live configuration before adding reviewed Lucasta packages.

Seven workflows passed at commit 6514b75; the live preflight failed before Kickstart validation. No ISO has been generated.
