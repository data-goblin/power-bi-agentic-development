# Verification log

One line per check: `YYYY-MM-DD <page> <what was checked against what>`.

2026-11-23 plugins/pbip/wiki/tmdl-hand-editing-gotchas.md te 0.8.1.1 validate and save-as on examples/bikes; Learn tmdl-overview and dax-user-defined-functions read
2026-11-23 plugins/pbip/wiki/tmdl-worked-example.md te 0.8.1.1 validate and save-as on examples/bikes; Learn tmdl-overview and dax-user-defined-functions read
2026-11-23 plugins/pbip/wiki/tmdl-user-defined-functions.md te 0.8.1.1 validate and save-as on examples/bikes; Learn tmdl-overview and dax-user-defined-functions read
2026-11-23 plugins/pbip/wiki/bim-to-tmdl.md te 0.8.1.1 validate and save-as on examples/bikes; Learn tmdl-overview and dax-user-defined-functions read
2026-11-23 plugins/pbip/wiki/pbip-entry-files.md schemas from microsoft/json-schemas, validate_pbip.py and pbir validate on examples/bikes
2026-11-23 plugins/pbip/wiki/pbip-rename-gaps.md schemas from microsoft/json-schemas, validate_pbip.py and pbir validate on examples/bikes
2026-11-23 plugins/pbip/wiki/pbip-copilot-folder.md schemas from microsoft/json-schemas, validate_pbip.py and pbir validate on examples/bikes
2026-11-23 plugins/pbip/wiki/pbir-schema-map.md semanticQuery 1.4.0, filterConfiguration 1.3.0, page 2.1.0 schemas read; pbir 0.9.33 help
2026-11-23 plugins/pbip/wiki/pbir-expression-values.md semanticQuery 1.4.0, filterConfiguration 1.3.0, page 2.1.0 schemas read; pbir 0.9.33 help
2026-11-23 plugins/pbip/wiki/pbir-filters.md semanticQuery 1.4.0, filterConfiguration 1.3.0, page 2.1.0 schemas read; pbir 0.9.33 help
2026-11-23 plugins/pbip/wiki/pbir-page-json.md semanticQuery 1.4.0, filterConfiguration 1.3.0, page 2.1.0 schemas read; pbir 0.9.33 help
2026-11-23 plugins/pbip/wiki/pbir-theme-cascade.md semanticQuery 1.4.0, filterConfiguration 1.3.0, page 2.1.0 schemas read; pbir 0.9.33 help
2026-11-23 plugins/tabular-editor/wiki/bpa-rule-format.md te 0.8.1.1 bpa run on Bikes and embedded examples; docs bpa.md read
2026-11-23 plugins/tabular-editor/wiki/bpa-dynamic-linq.md te 0.8.1.1 bpa run on Bikes and embedded examples; docs bpa.md read
2026-11-23 plugins/tabular-editor/wiki/bpa-model-annotations.md te 0.8.1.1 bpa run on Bikes and embedded examples; docs bpa.md read
2026-11-23 plugins/custom-visuals/wiki/deneb-2-migration.md checked against deneb.guide changelog and published capabilities.json
2026-11-23 plugins/custom-visuals/wiki/deneb-community-templates.md all 12 repository URLs returned 200 or a redirect
2026-11-23 plugins/custom-visuals/wiki/deneb-pbir-objects.md object properties read from capabilities.json; pbir 0.9.33 commands run on a scratch report
2026-11-23 plugins/custom-visuals/wiki/deneb-templates-v2.md example usermeta validated against deneb-template-usermeta-v2.json
2026-11-23 plugins/custom-visuals/wiki/pbiviz-7-gotchas.md compared with PowerBI-visuals-tools Changelog.md and the Learn certification page
2026-11-23 plugins/custom-visuals/wiki/r-visual-service-traps.md compared with Learn service R visuals page
2026-11-23 plugins/custom-visuals/wiki/script-visual-dataset-and-limits.md compared with Learn Python and R visual pages and the service package page
2026-11-23 plugins/custom-visuals/wiki/script-visuals-retirement.md compared with Learn script visuals overview dated 2026-11-06
2026-11-23 plugins/custom-visuals/wiki/svg-measure-gotchas.md checked against the SQLBI article; community claims marked Unverified
2026-11-23 plugins/custom-visuals/wiki/svg-measure-wiring-by-visual.md table and matrix steps run with pbir 0.9.33; card, slicer and image blocks carried over unrendered
2026-11-23 plugins/paginated-reports/wiki/paginated-example-reports.md ten public samples run through validate_rdl.py without errors
2026-11-23 plugins/paginated-reports/wiki/paginated-limits-and-differences.md compared with Learn paginated FAQ and performance guidance
2026-11-23 plugins/paginated-reports/wiki/paginated-publish-and-export.md REST page URLs return 200; flow and constraints carried over from earlier notes, not re-run
2026-11-23 plugins/paginated-reports/wiki/pbidataset-connection-and-fields.md starter passes validate_rdl.py; connect string rules from earlier repository notes
2026-11-23 plugins/paginated-reports/wiki/rdl-structure-and-order.md three starters and ten public samples pass validate_rdl.py
2026-11-23 plugins/fabric-cli/wiki/*.md ten pages condensed from the former references; fab commands checked against fab 1.7.0 help and read-only calls; REST bodies marked Unverified where not run
2026-11-23 plugins/etl/wiki/livy-api.md Livy token scopes and endpoints against Learn get-started-api-livy-session; session behaviour not run (consumes capacity)
2026-11-23 plugins/tabular-editor/wiki/bpa-ci-rule-set.md two rules run with te bpa run on the Bikes model (0 violations); prove-rules.py injects each violation and sees exit 1 with the rule ID
2026-11-23 plugins/tabular-editor/wiki/te-test-reconciliation-suite.md suites parse with te test list; te test run on a deployed service model passed 4 of 4 and failed the deliberate suite with exit 1 (runs not in verified_by, need a deployed model)
2026-11-23 plugins/semantic-models/wiki/daxlib-formatstring-udfs.md five DaxLib.FormatString functions and four measures pass te validate; a misspelled call and an extra argument each report DAX0002
2026-11-23 plugins/tabular-editor/wiki/tmdl-model-ci-workflow.md workflow passes actionlint and zizmor; its validate, bpa run and test list commands run on the Bikes example; deploy and test run steps not run
2026-11-23 plugins/reports/wiki/report-eval-gate-and-rubric.md case loads in claude plugin eval without grader warnings; check-gate.py accepts the reference solution with the released pbir; one real run scored 0 (no pbir and read-only workspace in the eval sandbox), rubric graders unscored
2026-11-23 plugins/custom-visuals/wiki/svg-measure-gotchas.md string ceiling re-read against Learn data types (about 32,000 characters for text, not stated for measure results); undocumented sort key claim removed
2026-11-23 plugins/custom-visuals/wiki/svg-measure-wiring-by-visual.md new card image and callout image areas re-read on the Learn card page; unsupported classic card claim removed
2026-11-23 plugins/dashboards/wiki/dashboard-dax-query-patterns.md four example queries parse with te util format-dax; selection-filter.dax parses once its placeholders are literals
2026-11-23 plugins/dashboards/wiki/dashboard-crossfilter-parameters.md unsourced Claude Dashboard wiring section removed
2026-11-23 plugins/paginated-reports/wiki/paginated-limits-and-differences.md undocumented document map claim removed; Learn FAQ re-read
2026-11-23 plugins/paginated-reports/wiki/rdl-structure-and-order.md unordered choice in the 2016/01 XSD of microsoft/RdlMigration re-read; untested reorder claim removed
2026-11-23 plugins/paginated-reports/wiki/paginated-publish-and-export.md 20 MB rdl limit confirmed on Learn; Fabric item definition re-read on Learn (rdl part plus optional .platform, create accepts a definition); Git folder layout claim removed
2026-11-23 plugins/paginated-reports/wiki/pbidataset-connection-and-fields.md earlier 10 minute DirectQuery timeout note removed, Learn FAQ 600 second default kept; identity provider GUID marked undocumented
2026-11-23 plugins/pbi-desktop/wiki/desktop-bridge.md bridge methods and theme reload note checked in the pbir 0.9.33 source and pbir desktop --help
2026-11-23 plugins/pbi-desktop/wiki/tom-gotchas.md untested PowerShell loading remark removed
2026-11-23 plugins/pbi-desktop/wiki/parallels-macos.md prlctl exec and Parallels Tools requirement re-read in the Parallels docs; dead source URL replaced; timeout and port file bullets removed
2026-11-23 plugins/pbip/wiki/bim-to-tmdl.md model.bim versus definition folder re-read on the Learn semantic model folder page
2026-11-23 plugins/pbip/wiki/pbip-rename-gaps.md pbir 0.9.33 replace_field and replace_table source searched for the listed locations; DAXQueries location re-read on Learn
2026-11-23 plugins/pbip/wiki/tmdl-hand-editing-gotchas.md expression named like a table still untested in Desktop, kept as a warning
2026-11-23 plugins/reports/wiki/pbir-desktop-bridge.md theme reload note taken from the pbir 0.9.33 source
2026-11-23 plugins/reports/wiki/report-custom-visual-choice.md licensed visual environments re-read on Learn; organizational visuals in Report Server re-read on the Fabric admin page
2026-11-23 plugins/reports/wiki/report-filter-pane.md publish to web and the filter pane re-read on Learn
2026-11-23 plugins/reports/wiki/report-usage-sources.md 200 requests per hour re-read on the REST page; 30 and 60 minute lag re-read on Track user activities
2026-11-23 plugins/semantic-models/wiki/copilot-ai-metadata.md 10,000 character AI instructions limit confirmed; hidden field behaviour re-read on the AI data schema page; undocumented 200 character description limit removed
2026-11-23 plugins/tabular-editor/wiki/bpa-model-annotations.md object level BestPracticeAnalyzer_IgnoreRules annotation run with te bpa run on examples/bpa/object-ignore: only the annotated measure is skipped
2026-11-23 plugins/fabric-cli/wiki/connections.md Update Connection and workspace identity claims against Learn and fab set docs; unrun caveats and unsourced OAuth2 notes removed
2026-11-23 plugins/fabric-cli/wiki/dashboards.md admin dashboard rate limits (50 per hour or 5 per minute; 200 per hour) against the Power BI admin REST pages
2026-11-23 plugins/fabric-cli/wiki/dataflows.md Gen2 service principal and item-filter limits against Learn dataflow-gen2-public-apis; job id read from the Location header
2026-11-23 plugins/fabric-cli/wiki/folders.md Git integration folder behaviour corrected against Learn git-integration-process (folders are mirrored)
2026-11-23 plugins/fabric-cli/wiki/gateways.md request bodies against Learn update-datasource, bind-to-gateway and get-datasource-status samples
2026-11-23 plugins/fabric-cli/wiki/org-apps.md OrgApp support in fab (1.9.0 release notes) and admin apps limit of 200 per hour against Learn
2026-11-23 plugins/fabric-cli/wiki/paginated-reports.md .rdl import rules against Learn post-import-in-group; 20 MB claim dropped (no Learn source)
2026-11-23 plugins/fabric-cli/wiki/scorecards.md goal, goal value and status rule bodies against Learn request definitions
2026-11-23 plugins/fabric-cli/wiki/tags.md tag caps against Learn tags-overview; unsourced cap error behaviour dropped; fab api -i file path against fab docs
2026-11-23 plugins/fabric-cli/wiki/workspaces.md fab assign F SKU rule from fab 1.7.0 source, Spark settings commands from fab docs; XMLA SKU claim and 202 handling claim dropped
2026-11-23 plugins/etl/wiki/livy-api.md Code.AccessStorage.All requirement and Runtime 2.0 versions against Learn; cold start and runtime library notes dropped
2026-11-23 plugins/fabric-cli/wiki/workspaces.md non-F SKU capacity rejection re-read in the fab 1.9.0 source; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/folders.md fab desc .Folder command list checked on 1.9.0; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/connections.md fab mkdir connection parameter keys re-read in the fab 1.9.0 source; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/tags.md no tag command in fab 1.9.0 help; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/org-apps.md OrgApp and OrgAppAudience item types checked with fab desc on 1.9.0; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/gateways.md fab desc .Gateway command list checked on 1.9.0; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/dashboards.md fab commands checked against 1.9.0 help; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/dataflows.md fab commands checked against 1.9.0 help; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/paginated-reports.md fab commands checked against 1.9.0 help; tools bumped to fab 1.9.0
2026-11-23 plugins/fabric-cli/wiki/scorecards.md fab commands checked against 1.9.0 help; tools bumped to fab 1.9.0
2026-11-23 plugins/etl/wiki/livy-api.md fab commands checked against 1.9.0 help; tools bumped to fab 1.9.0
2026-12-22 plugins/custom-visuals/wiki/deneb-pbir-objects.md pbir 1.0.0 add deneb, visuals deneb, cp and set run on a scratch report
2026-12-22 plugins/custom-visuals/wiki/svg-measure-wiring-by-visual.md pbir 1.0.0 measure add, bind, set and visuals image run on a scratch report
2026-12-22 plugins/pbi-desktop/wiki/desktop-bridge.md pbir 1.0.0 desktop help and bridge client source; no live Desktop
2026-12-22 plugins/pbip/wiki/pbip-entry-files.md schema versions from microsoft/json-schemas; validate_pbip.py and pbir 1.0.0 validate on examples/bikes
2026-12-22 plugins/pbip/wiki/pbip-rename-gaps.md pbir 1.0.0 fields replace source and a sparkline fixture
2026-12-22 plugins/pbip/wiki/pbir-expression-values.md pbir 1.0.0 schema describe and visuals cf help
2026-12-22 plugins/pbip/wiki/pbir-filters.md pbir 1.0.0 add filter help
2026-12-22 plugins/pbip/wiki/pbir-page-json.md pbir 1.0.0 validate --fields --strict on examples/bikes; pages set-tooltip help
2026-12-22 plugins/pbip/wiki/pbir-schema-map.md schema versions from microsoft/json-schemas; pbir 1.0.0 schema upgrade help
2026-12-22 plugins/pbip/wiki/pbir-theme-cascade.md pbir 1.0.0 theme and validate help
2026-12-22 plugins/reports/wiki/pbir-conditional-formatting.md pbir 1.0.0 visuals cf, get and set run on a scratch report
2026-12-22 plugins/reports/wiki/pbir-desktop-bridge.md pbir 1.0.0 desktop help and source; no live Desktop
2026-12-22 plugins/reports/wiki/pbir-extension-measures.md pbir 1.0.0 dax measures add, mv and rm run on a scratch report
2026-12-22 plugins/reports/wiki/pbir-model-rename-cascade.md pbir 1.0.0 fields replace and visuals bind run on a scratch report
2026-12-22 plugins/reports/wiki/pbir-render-verification.md pbir 1.0.0 get, visuals format, set and unset run on a scratch report
2026-12-22 plugins/reports/wiki/pbir-structural-gotchas.md pbir 1.0.0 filters, reference lines, error bars and bookmarks run on a scratch report
2026-12-22 plugins/reports/wiki/report-accessibility-audit.md pbir 1.0.0 get and ls run on a scratch report
2026-12-22 plugins/reports/wiki/report-custom-visual-choice.md pbir 1.0.0 visuals deneb and add annotation help
2026-12-22 plugins/reports/wiki/report-eval-gate-and-rubric.md check-gate.py run with pbir 1.0.0
2026-12-22 plugins/reports/wiki/report-filter-pane.md pbir 1.0.0 mv on a filter path run on a scratch report
2026-12-22 plugins/reports/wiki/report-governance-audit.md pbir 1.0.0 access help and model on a thick report
2026-12-22 plugins/reports/wiki/report-interactivity.md pbir 1.0.0 interactions, bookmarks, slicer and field parameter commands run on a scratch report
2026-12-22 plugins/reports/wiki/report-kpi-cards.md pbir 1.0.0 schema roles and add visual run on a scratch report
2026-12-22 plugins/reports/wiki/report-mobile-layout.md pbir 1.0.0 visuals mobile run on a scratch report
2026-12-22 plugins/reports/wiki/report-performance-audit.md pbir 1.0.0 schema describe and set of totals properties
2026-12-22 plugins/reports/wiki/report-tables-and-matrices.md pbir 1.0.0 schema describe tableEx grid, width and density commands
2026-12-22 plugins/reports/wiki/report-theme-cascade.md theme schema 2.160; pbir 1.0.0 theme commands and validate --theme
2026-12-22 plugins/reports/wiki/report-tooltips-and-annotations.md pbir 1.0.0 tooltip and annotation commands run on a scratch report
2026-12-22 plugins/reports/wiki/report-usage-interpretation.md pbir 1.0.0 usage, access and ls help
2026-12-22 plugins/reports/wiki/report-usage-sources.md pbir 1.0.0 usage and access help
2026-12-31 plugins/pbi-desktop/wiki/desktop-bridge.md setting location, default, registry policy and one-operation limit checked on the Learn bridge overview
2026-12-31 plugins/reports/wiki/pbir-desktop-bridge.md setting location and default checked on the Learn bridge overview
2026-12-31 plugins/fabric-cli/wiki/dataflows.md service principal refresh and definition parts checked on the Learn dataflow and service principal pages
2026-12-31 plugins/semantic-models/wiki/direct-lake.md calculated columns and calculated tables checked on the Learn overview
2026-12-31 plugins/pbi-desktop/wiki/tom-gotchas.md client library versions checked on Learn and NuGet
2026-12-31 plugins/reports/wiki/report-custom-visual-choice.md tenant setting names and AppSource updates checked on the Fabric admin page
2026-12-31 plugins/reports/wiki/report-tables-and-matrices.md column width options checked on the Learn table and matrix pages and in pbir schema describe
2026-12-31 plugins/paginated-reports/wiki/paginated-publish-and-export.md capacity, license and Azure SQL sign-in checked on the Learn FAQ and data sources pages
2026-12-31 plugins/custom-visuals/wiki/script-visual-dataset-and-limits.md viewer license checked on the Learn R visuals page
2026-12-31 plugins/reports/wiki/report-kpi-cards.md card trend chart checked on the Learn card page
2026-12-31 plugins/reports/wiki/report-theme-cascade.md theme update step checked on the Learn report themes page
2026-12-31 plugins/fabric-cli/wiki/org-apps.md limits checked on the Learn org apps page
2026-12-31 plugins/paginated-reports/wiki/pbidataset-connection-and-fields.md time limits checked on the Learn FAQ and data sources pages
2026-12-31 plugins/fabric-cli/wiki/tags.md permission to apply tags checked on the Learn tags overview
2026-12-31 plugins/custom-visuals/wiki/svg-measure-wiring-by-visual.md SVG image steps checked on the Learn card page
2026-12-31 plugins/fabric-cli/wiki/workspaces.md default Spark runtime checked on the Learn Runtime 2.0 page
2026-12-31 plugins/pbip/wiki/pbir-theme-cascade.md checked against its cited sources
2026-12-31 plugins/pbip/wiki/pbir-schema-map.md corrected and checked against its cited sources
2026-12-31 plugins/pbip/wiki/pbip-copilot-folder.md checked against its cited sources
2026-12-31 plugins/pbip/wiki/tmdl-user-defined-functions.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-theme-cascade.md corrected and checked against its cited sources
2026-12-31 plugins/reports/wiki/report-interactivity.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-filter-pane.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-mobile-layout.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-performance-audit.md corrected and checked against its cited sources
2026-12-31 plugins/reports/wiki/report-usage-sources.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-usage-interpretation.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-accessibility-audit.md checked against its cited sources
2026-12-31 plugins/reports/wiki/pbir-conditional-formatting.md corrected and checked against its cited sources
2026-12-31 plugins/reports/wiki/report-tooltips-and-annotations.md checked against its cited sources
2026-12-31 plugins/reports/wiki/pbir-structural-gotchas.md checked against its cited sources
2026-12-31 plugins/reports/wiki/pbir-render-verification.md checked against its cited sources
2026-12-31 plugins/reports/wiki/report-governance-audit.md corrected and checked against its cited sources
2026-12-31 plugins/reports/wiki/pbir-extension-measures.md checked against its cited sources
2026-12-31 plugins/pbi-desktop/wiki/desktop-bridge.md corrected and checked against its cited sources
2026-12-31 plugins/pbi-desktop/wiki/trace-capture.md checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/script-visuals-retirement.md corrected and checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/script-visual-dataset-and-limits.md corrected and checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/r-visual-service-traps.md checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/pbiviz-7-gotchas.md corrected and checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/deneb-2-migration.md corrected and checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/deneb-pbir-objects.md checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/svg-measure-gotchas.md corrected and checked against its cited sources
2026-12-31 plugins/paginated-reports/wiki/paginated-limits-and-differences.md checked against its cited sources
2026-12-31 plugins/paginated-reports/wiki/paginated-publish-and-export.md corrected and checked against its cited sources
2026-12-31 plugins/dashboards/wiki/dashboard-crossfilter-parameters.md checked against its cited sources
2026-12-31 plugins/dashboards/wiki/dashboard-query-benchmarks.md checked against its cited sources
2026-12-31 plugins/fabric-cli/wiki/workspaces.md corrected and checked against its cited sources
2026-12-31 plugins/fabric-cli/wiki/folders.md corrected and checked against its cited sources
2026-12-31 plugins/fabric-cli/wiki/paginated-reports.md checked against its cited sources
2026-12-31 plugins/fabric-cli/wiki/connections.md corrected and checked against its cited sources
2026-12-31 plugins/etl/wiki/livy-api.md checked against its cited sources
2026-12-31 plugins/semantic-models/wiki/incremental-refresh.md checked against its cited sources
2026-12-31 plugins/semantic-models/wiki/copilot-ai-metadata.md corrected and checked against its cited sources
2026-12-31 plugins/semantic-models/wiki/daxlib-formatstring-udfs.md checked against its cited sources
2026-12-31 plugins/semantic-models/wiki/udf-authoring.md checked against its cited sources
2026-12-31 plugins/semantic-models/wiki/calculation-groups.md corrected and checked against its cited sources
2026-12-31 plugins/semantic-models/wiki/direct-lake.md corrected and checked against its cited sources
2026-12-31 plugins/custom-visuals/wiki/deneb-community-templates.md every repository link returned 200; one moved link replaced
2026-12-31 plugins/tabular-editor/wiki/bpa-rule-format.md rule count and verified_by command run on te 0.8.2.2
