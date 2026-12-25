# Changelog

## 0.7.0

`compare` returns its findings in English only: the parameter `language` and the German texts are removed. Migration: drop `language = ...` from a call of `compare`; read the `rule` of a finding to show a text of your own.

## 0.6.0

Compare invoice positions by ID, including unit, price, net, tax, currency and payment differences.

## 0.5.0

CII and UBL invoices, reading and validation. CI checks the count and rate of matching KoSIT verdicts.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_einv. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Use v0.5.0 for main and v0.5.0-702 for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
