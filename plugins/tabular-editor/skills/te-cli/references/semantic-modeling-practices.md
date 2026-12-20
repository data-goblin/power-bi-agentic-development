# Model object commands

Pass the model on each call or use the same connected shell. Review each mutation without `--save` first.

## Relationship paths

- Use `te list Relationships --paths-only` for `Relationships/{guid}` paths. The arrow syntax in `te add "Sales[ProductKey]->Product[ProductKey]" --save` applies only at creation.
- Check direction with `te get "Relationships/{guid}" --properties`. Change it with `te set "Relationships/{guid}" -p CrossFilteringBehavior=OneDirection --save`. Inspect `SecurityFilteringBehavior` separately.
- For a measure move, check `te deps "Sales/Revenue"` and update report bindings after `te move Sales/Revenue "_Measures/Revenue" --save`.

Sources: [Understand star schema (MS Learn)](https://learn.microsoft.com/power-bi/guidance/star-schema), [The importance of star schemas (SQLBI)](https://www.sqlbi.com/articles/the-importance-of-star-schemas-in-power-bi/), [Star schema or single table (SQLBI)](https://www.sqlbi.com/articles/power-bi-star-schema-or-single-table/), [Header/Detail vs Star Schema (SQLBI)](https://www.sqlbi.com/articles/header-detail-vs-star-schema-models-in-tabular-and-power-bi/), [Naming conventions (Tabular Editor)](https://tabulareditor.com/blog/naming-conventions-for-power-bi-semantic-models).

Sources: [Relationships (SQLBI)](https://www.sqlbi.com/articles/relationships-in-power-bi-and-tabular-models/), [Bi-directional guidance (MS Learn)](https://learn.microsoft.com/power-bi/guidance/relationships-bidirectional-filtering), [Bidirectional ambiguity (SQLBI)](https://www.sqlbi.com/articles/bidirectional-relationships-and-ambiguity-in-dax/), [Many-to-many guidance (MS Learn)](https://learn.microsoft.com/power-bi/guidance/relationships-many-to-many), [Regular and limited relationships (SQLBI)](https://www.sqlbi.com/articles/strong-and-weak-relationships-in-power-bi/), [Active vs inactive (MS Learn)](https://learn.microsoft.com/power-bi/guidance/relationships-active-inactive), [Ambiguous paths (Tabular Editor)](https://tabulareditor.com/blog/there-are-ambiguous-paths-in-power-bi).

## Size and metadata

- Rank columns with `te vertipaq --columns --detail --top 20 -s ws -d model`. For CI, export statistics with `te vertipaq --export stats.vpax` and use `te bpa run --rules rules.json --vpax stats.vpax`.
- Before removing a candidate from `te deps --unused --hidden`, check `te deps Sales/SomeCol --downstream` and external consumers. Preview with `te remove Sales/SomeCol`. Disabling `IsAvailableInMDX` affects Excel users.
- Find missing formats with `te get Measures --where FormatString= --ls --paths-only`. Set multiple properties in one call, for example `te set Sales/CustomerKey -p IsHidden=true -p SummarizeBy=None --save`.
- Set the sort column with `te set Date/MonthName -p SortByColumn=MonthNumber --save`. For the date table use `te set Date -p DataCategory=Time --save` and `te set Date/Date -p IsKey=true --save`. Check contiguity separately on the live model.
- Look for auto date tables with `te list "LocalDateTable_*"` and `te list "DateTableTemplate_*"`. Disable automatic creation at the source before removing any.

Sources: [Optimizing high cardinality columns (SQLBI)](https://www.sqlbi.com/articles/optimizing-high-cardinality-columns-in-vertipaq/), [Data reduction techniques (MS Learn)](https://learn.microsoft.com/power-bi/guidance/import-modeling-data-reduction), [Optimizing semantic model size (Tabular Editor)](https://tabulareditor.com/blog/a-comprehensive-guide-to-optimizing-semantic-model-size-in-power-bi-and-fabric), [Date or Integer for dates (SQLBI)](https://www.sqlbi.com/articles/choosing-between-date-or-integer-to-represent-dates-in-power-bi-and-tabular/), [Choosing numeric data types (SQLBI)](https://www.sqlbi.com/articles/choosing-numeric-data-types-in-dax/), [Costs of relationships (SQLBI)](https://www.sqlbi.com/articles/costs-of-relationships-in-dax/).

Sources: [Star schema - Measures (MS Learn)](https://learn.microsoft.com/power-bi/guidance/star-schema#measures), [Prepare a model for Copilot (MS Learn)](https://learn.microsoft.com/power-bi/create-reports/tutorial-copilot-power-bi-prepare-model), [Semantic model best practices for data agent (MS Learn)](https://learn.microsoft.com/fabric/data-science/semantic-model-best-practices), [Sort By Column side effects (SQLBI)](https://www.sqlbi.com/articles/side-effects-in-dax-of-the-sort-by-column-setting/), [Built-in BPA rules (Tabular Editor)](https://docs.tabulareditor.com/en/features/built-in-bpa-rules.html), [Naming conventions (Tabular Editor)](https://tabulareditor.com/blog/naming-conventions-for-power-bi-semantic-models).

Sources: [Date tables guidance (MS Learn)](https://learn.microsoft.com/power-bi/guidance/model-date-tables), [Mark as Date table (SQLBI)](https://www.sqlbi.com/articles/mark-as-date-table/), [Auto date/time guidance (MS Learn)](https://learn.microsoft.com/power-bi/guidance/auto-date-time), [Blank in date columns (SQLBI)](https://www.sqlbi.com/articles/blank-in-date-columns-and-dax-time-intelligence-functions/).

## Calculation groups

Set `te set . -p DiscourageImplicitMeasures=true --save` before adding the first group. Use `<group>/CalculationItems/<item>` to disambiguate a column with the same name.

```bash
te add "Time Intelligence" -t CalcGroup --model ./model --save
te add "Time Intelligence/YTD" -t CalcItem -p Expression="CALCULATE(SELECTEDMEASURE(), DATESYTD('Date'[Date]))" -p Ordinal=0 -p FormatStringExpression="SELECTEDMEASUREFORMATSTRING()" --model ./model --save
te get "Time Intelligence/YTD" --model ./model      # confirm; Settable: Description, Expression, Ordinal, FormatStringExpression, Name
```

`Expression`, `Ordinal`, `FormatStringExpression` and `Description` are the settable `CalculationItem` properties. Items are addressed as `<group>/<item>` (or `<group>/CalculationItems/<item>` when a column shares the name); `te list "Time Intelligence/CalculationItems" --paths-only` prints them. On the group itself, `te get` lists `CalculationGroupPrecedence`, `NoSelectionExpression`, `MultipleOrEmptySelectionExpression` and their format-string variants as settable.

Sources: [Calculated columns and measures (SQLBI)](https://www.sqlbi.com/articles/calculated-columns-and-measures-in-dax/), [DAX calculated columns vs Power Query (SQLBI)](https://www.sqlbi.com/articles/comparing-dax-calculated-columns-with-power-query-computed-columns/), [Data reduction - custom columns (MS Learn)](https://learn.microsoft.com/power-bi/guidance/import-modeling-data-reduction#preference-for-custom-columns), [Calculation groups (MS Learn)](https://learn.microsoft.com/analysis-services/tabular-models/calculation-groups), [Understanding calculation groups (SQLBI)](https://www.sqlbi.com/articles/understanding-calculation-groups/), [Controlling format strings in calculation groups (SQLBI)](https://www.sqlbi.com/articles/controlling-format-strings-in-calculation-groups/).

## Roles

- Use a UPN column in the security mapping. Validate the filter as both a known and an unmapped viewer. Workspace editors bypass RLS.
- Role membership is additive. Combining RLS and OLS across roles can cause a query error. Keep both in the same role and verify propagation through active relationships.
- Inspect table permissions with `te get "Roles/RegionManagers/TablePermissions/Sales" --properties`. To hide both data and metadata use `te set "Roles/RegionManagers/TablePermissions/Sales" -p MetadataPermission=None --save`.

```bash
te add Roles/RegionManagers -t Role -p ModelPermission=Read --model ./model --save
te add "Roles/RegionManagers/TablePermissions/Access" -t TablePermission -p FilterExpression="'Access'[UPN] = USERPRINCIPALNAME()" --model ./model --save
te validate --model ./model
te deploy --model ./model --target-server ws --target-database model --deploy-roles --deploy-role-members --ci github
```

Sources: [RLS guidance (MS Learn)](https://learn.microsoft.com/power-bi/guidance/rls-guidance), [Security cost (SQLBI)](https://www.sqlbi.com/articles/security-cost-in-analysis-services-tabular/), [RLS with inactive relationships (SQLBI)](https://www.sqlbi.com/articles/dax-limitations-with-inactive-relationships-and-row-level-security-rls/), [Object-level security (MS Learn)](https://learn.microsoft.com/analysis-services/tabular-models/object-level-security), [OLS in Power BI (Tabular Editor)](https://tabulareditor.com/blog/ols-in-power-bi), [RLS in Power BI semantic models (Tabular Editor)](https://tabulareditor.com/blog/row-level-security-in-power-bi-semantic-models), [Using the BPA (Tabular Editor)](https://docs.tabulareditor.com/common/using-bpa.html).
