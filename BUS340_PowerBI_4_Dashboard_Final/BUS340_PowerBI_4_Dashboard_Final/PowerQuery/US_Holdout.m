let
    Monthly = Table.Sort(US_Monthly, {{"MonthStart", Order.Ascending}}),
    N = Table.RowCount(Monthly),
    Train = Table.FirstN(Monthly, N-6),
    Test = Table.LastN(Monthly, 6),
    History = Table.SelectColumns(Train, {"MonthStart","AISharePct"}),
    Shift = Table.TransformColumns(History, {{"MonthStart", each Date.AddMonths(_, 12), type date}}),
    RenameHistory = Table.RenameColumns(Shift, {{"AISharePct", "SeasonalNaivePredictedPct"}}),
    Join = Table.NestedJoin(Test, {"MonthStart"}, RenameHistory, {"MonthStart"}, "Match", JoinKind.LeftOuter),
    Expand = Table.ExpandTableColumn(Join,"Match",{"SeasonalNaivePredictedPct"},{"SeasonalNaivePredictedPct"}),
    Select = Table.SelectColumns(Expand, {"MonthStart","AISharePct","SeasonalNaivePredictedPct"}),
    Rename = Table.RenameColumns(Select, {{"AISharePct","ActualSharePct"}}),
    Error = Table.AddColumn(Rename,"SeasonalNaiveError",each
        if [SeasonalNaivePredictedPct] = null then null else [ActualSharePct]-[SeasonalNaivePredictedPct],type number),
    AbsError = Table.AddColumn(Error,"SeasonalNaiveAbsError", each if [SeasonalNaiveError]=null then null else Number.Abs([SeasonalNaiveError]), type number),
    APE = Table.AddColumn(AbsError,"SeasonalNaiveAPE", each if [ActualSharePct] = 0 or [SeasonalNaiveAbsError]=null
        then null else 100 * [SeasonalNaiveAbsError] / Number.Abs([ActualSharePct]), type number)
in APE
