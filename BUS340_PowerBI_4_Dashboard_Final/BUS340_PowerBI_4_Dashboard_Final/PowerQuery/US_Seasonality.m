let
    // Train-only monthly patterns and trend-adjusted month effects.
    Source = Table.Sort(US_Monthly, {{"MonthStart", Order.Ascending}}),
    N = Table.RowCount(Source),
    Train = Table.FirstN(Source, N-6),
    Indexed = Table.AddIndexColumn(Train, "t", 0, 1, Int64.Type),
    xs = List.Transform(Indexed[t], each Number.From(_)),
    ys = Indexed[AISharePct],
    mx = List.Average(xs), my = List.Average(ys),
    Cov = List.Sum(List.Transform(List.Positions(xs), (i) => (xs{i}-mx)*(ys{i}-my))),
    Var = List.Sum(List.Transform(xs, (x) => (x-mx)*(x-mx))),
    Slope = if Var = 0 then 0 else Cov/Var,
    Intercept = my - Slope*mx,
    Detrended = Table.AddColumn(Indexed, "DetrendedSharePct", each [AISharePct] - (Intercept + Slope * [t]), type number),
    Grouped = Table.Group(Detrended, {"MonthNumber","MonthName"},
        {{"MonthAveragePct", each List.Average([AISharePct]), type number},
         {"AdditiveSeasonalEffectPctPoints", each List.Average([DetrendedSharePct]), type number},
         {"MonthsObserved", each Table.RowCount(_), Int64.Type}}),
    IndexedSeason = Table.AddColumn(Grouped, "SeasonalIndex", each if my = 0 then null else [MonthAveragePct]/my, type number)
in Table.Sort(IndexedSeason, {{"MonthNumber", Order.Ascending}})
