# Samples for the PKI tests

All files besides this one, the script and `xca_*.crt` were made once with OpenSSL (3.5) by `make_fixtures.sh` and are committed. The keys are test keys without any value; `test` is the password of the encrypted ones.

The certificates, requests and revocation lists are **stand-ins for real XCA exports**. `xca_tls_server.crt` is a real one, made by hand in XCA 2.9.0 with the template TLS_server; `xca_company_ca.crt` and `xca_root.crt` are the CA certificates TrustNet issued for it. The other samples (TLS_client, CA template, request, revocation list) are still missing (docs/konzept/technik/Architektur.md §9).
