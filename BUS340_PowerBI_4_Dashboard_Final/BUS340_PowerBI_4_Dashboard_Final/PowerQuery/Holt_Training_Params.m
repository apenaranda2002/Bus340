let
    Monthly = Table.Sort(US_Monthly, {{"MonthStart", Order.Ascending}}),
    Training = Table.FirstN(Monthly, Table.RowCount(Monthly)-6),
    Vals = List.Buffer(Training[AISharePct]),
    Fit = (ys as list, alpha as number, beta as number) as record =>
    let
        v = List.Buffer(ys),
        Init = [Level = v{0}, Trend = v{1} - v{0}, SSE = 0.0, AbsError = 0.0, N = 0],
        Done = List.Accumulate(List.Skip(v, 1), Init, (s, y) =>
            let
                OneAhead = s[Level] + s[Trend],
                Error = y - OneAhead,
                L = alpha * y + (1 - alpha) * OneAhead,
                B = beta * (L - s[Level]) + (1 - beta) * s[Trend]
            in
                [Level = L, Trend = B, SSE = s[SSE] + Error*Error,
                 AbsError = s[AbsError] + Number.Abs(Error), N = s[N] + 1]),
        Result = [Level = Done[Level], Trend = Done[Trend],
                  RMSE = Number.Sqrt(Done[SSE] / Done[N]),
                  OneStepMAE = Done[AbsError] / Done[N]]
    in Result,
Alphas = {0.2,0.4,0.6,0.8,0.95},
Betas = {0.05,0.15,0.3,0.5},
Grid = List.Combine(List.Transform(Alphas, (a) => List.Transform(Betas, (b) => [A=a, B=b]))),
Candidates = List.Transform(Grid, (p) =>
    let r = Fit(Vals, p[A], p[B]) in [Alpha=p[A], Beta=p[B], RMSE=r[RMSE],
                                      OneStepMAE=r[OneStepMAE], Level=r[Level], Trend=r[Trend]]),
Best = List.First(List.Sort(Candidates, (a,b) =>
     if a[RMSE] < b[RMSE] then -1 else if a[RMSE] > b[RMSE] then 1 else 0)),
    Output = #table(type table [Model=text, Alpha=number, Beta=number, TrainingRMSE=number,
        TrainingOneStepMAE=number, LastLevel=number, LastTrend=number,
        TrainingMonths=Int64.Type, TrainingLastMonth=date],
      {{"Holt linear smoothing", Best[Alpha], Best[Beta], Best[RMSE],Best[OneStepMAE],Best[Level],Best[Trend],
        List.Count(Vals), List.Max(Training[MonthStart])}})
in Output
