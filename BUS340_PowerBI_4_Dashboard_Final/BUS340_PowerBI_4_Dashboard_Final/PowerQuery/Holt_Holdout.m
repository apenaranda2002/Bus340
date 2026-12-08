let
    P = Holt_Training_Params{0},
    Test = Table.LastN(Table.Sort(US_Monthly, {{"MonthStart", Order.Ascending}}), 6),
    TestIdx = Table.AddIndexColumn(Test,"Horizon",1,1,Int64.Type),
    Pred = Table.AddColumn(TestIdx, "HoltPredictedPct", each P[LastLevel] + [Horizon]*P[LastTrend], type number),
    Rename = Table.RenameColumns(Pred, {{"AISharePct", "ActualSharePct"}}),
    Error = Table.AddColumn(Rename, "HoltError", each [ActualSharePct]-[HoltPredictedPct],type number),
    AbsErr = Table.AddColumn(Error,"HoltAbsError",each Number.Abs([HoltError]),type number),
    APE = Table.AddColumn(AbsErr,"HoltAPE", each if [ActualSharePct]=0 then null else
        100*[HoltAbsError]/Number.Abs([ActualSharePct]), type number),
    Keep = Table.SelectColumns(APE,{"MonthStart","Horizon","ActualSharePct","HoltPredictedPct","HoltError","HoltAbsError","HoltAPE"})
in Keep
