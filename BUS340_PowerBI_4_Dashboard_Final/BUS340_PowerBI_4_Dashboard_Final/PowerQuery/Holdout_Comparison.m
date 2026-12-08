let
    Base = Table.SelectColumns(US_Holdout,{"MonthStart","ActualSharePct","SeasonalNaivePredictedPct","SeasonalNaiveAbsError","SeasonalNaiveAPE"}),
    Holt = Table.SelectColumns(Holt_Holdout,{"MonthStart","HoltPredictedPct","HoltError","HoltAbsError","HoltAPE"}),
    Joined = Table.NestedJoin(Base,{"MonthStart"},Holt,{"MonthStart"},"Fit",JoinKind.LeftOuter),
    Result = Table.ExpandTableColumn(Joined,"Fit",{"HoltPredictedPct","HoltError","HoltAbsError","HoltAPE"},
        {"HoltPredictedPct","HoltError","HoltAbsError","HoltAPE"})
in Result
