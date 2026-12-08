let
    Source = Table.SelectRows(US_Monthly_Audit, each [IsComplete] = true),
    // Exclude incomplete months rather than silently filling missing days with zero.
    Selected = Table.SelectColumns(Source,
        {"MonthStart","AISharePct","DaysObserved","Year","MonthNumber","MonthName"}),
    Sorted = Table.Sort(Selected, {{"MonthStart", Order.Ascending}})
in Sorted
