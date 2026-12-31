---
type: llm
weight: 1
---

PASS if the reply uses the `format` field (PBIR or PBIRLegacy) of the reports response and says that the API can leave it out, with the item definition format or the pbir tool as the fallback. FAIL if it claims that the field does not exist, or treats it as always present.
