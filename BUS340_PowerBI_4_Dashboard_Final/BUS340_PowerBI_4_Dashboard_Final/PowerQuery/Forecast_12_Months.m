let
    LastM = List.Max(US_Monthly[MonthStart]),
    H = Holt_All_Params{0},
    Selected = Table.SelectRows(Model_Comparison, each [IsSelected]=true){0},
    Horizon = Table.FromList({1..12}, Splitter.SplitByNothing(),{"Horizon"}),
    WithMonth = Table.AddColumn(Horizon,"MonthStart",each Date.AddMonths(LastM,[Horizon]),type date),
    JoinedPrior = Table.NestedJoin(
        Table.AddColumn(WithMonth,"PriorMonth",each Date.AddMonths([MonthStart],-12),type date),
        {"PriorMonth"},US_Monthly,{"MonthStart"},"LastYear",JoinKind.LeftOuter),
    WithPrior = Table.ExpandTableColumn(JoinedPrior,"LastYear",{"AISharePct"},{"SeasonalNaiveForecastPct"}),
    HoltPred = Table.AddColumn(WithPrior,"HoltForecastPct",each H[LastLevel]+[Horizon]*H[LastTrend],type number),
    Chosen = Table.AddColumn(HoltPred,"SelectedForecastPct",each
        if Selected[Model]="Holt linear smoothing" then [HoltForecastPct] else [SeasonalNaiveForecastPct],type number),
    ModelName = Table.AddColumn(Chosen,"SelectedModel",each Selected[Model],type text),
    // Conditional Gaussian 95% intervals with a fixed-parameter approximation:
    // Holt additive-error recursion: level innovation alpha*e and trend innovation alpha*beta*e.
    // h-step variance multiplier = 1 + sum(j=1..h-1) (alpha+j*alpha*beta)^2.
    // Seasonal-naive: use RMS of same-month-last-year errors as one-year forecast-error scale.
    PastVals = US_Monthly[AISharePct],
    PastN = List.Count(PastVals),
    SeasonalSquared = List.Transform({12..(PastN-1)}, (i) => Number.Power(PastVals{i}-PastVals{i-12},2)),
    SeasonalRMSE = Number.Sqrt(List.Average(SeasonalSquared)),
    Margin = Table.AddColumn(ModelName,"Approx95Margin",each
        let h = [Horizon],
            Sigma = H[InSampleRMSE],
            Extra = if h <= 1 then 0 else List.Sum(List.Transform({1..(h-1)},
                (j) => Number.Power(H[Alpha] + j*H[Alpha]*H[Beta],2))),
            ForecastSE = if Selected[Model] = "Holt linear smoothing"
                then Sigma * Number.Sqrt(1+Extra) else SeasonalRMSE
        in 1.96 * ForecastSE, type number),
    Lower = Table.AddColumn(Margin,"ApproxLower95",each List.Max({0,[SelectedForecastPct]-[Approx95Margin]}),type number),
    Upper = Table.AddColumn(Lower,"ApproxUpper95",each List.Min({100,[SelectedForecastPct]+[Approx95Margin]}),type number),
    Keep = Table.SelectColumns(Upper,{"MonthStart","Horizon","SelectedModel","SelectedForecastPct",
        "ApproxLower95","ApproxUpper95","SeasonalNaiveForecastPct","HoltForecastPct"})
in Keep
