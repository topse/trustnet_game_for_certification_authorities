# Samples for the PKI tests

All files besides this one and the script were made once with OpenSSL (3.5) by `make_fixtures.sh` and are committed. The keys are test keys without any value; `test` is the password of the encrypted ones.

The certificates, requests and revocation lists are **stand-ins for real XCA exports** (README.md §7 of the project). Exports made by hand in XCA 2.9.0 belong next to them and are checked the same way (docs/konzept/technik/Architektur.md §9).
