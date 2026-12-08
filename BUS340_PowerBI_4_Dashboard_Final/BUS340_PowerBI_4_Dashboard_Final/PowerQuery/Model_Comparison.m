let
    B = Holdout_Comparison,
    NaiveMAE = List.Average(List.RemoveNulls(B[SeasonalNaiveAbsError])),
    HoltMAE = List.Average(List.RemoveNulls(B[HoltAbsError])),
    NaiveMAPE = List.Average(List.RemoveNulls(B[SeasonalNaiveAPE])),
    HoltMAPE = List.Average(List.RemoveNulls(B[HoltAPE])),
    NaiveRMSE = Number.Sqrt(List.Average(List.Transform(List.RemoveNulls(B[SeasonalNaiveAbsError]),each _*_))),
    HoltRMSE = Number.Sqrt(List.Average(List.Transform(List.RemoveNulls(B[HoltAbsError]),each _*_))),
    Best = if HoltMAE <= NaiveMAE then "Holt linear smoothing" else "Seasonal naive",
    T = #table(type table [Model=text,MAE=number,MAPE=number,RMSE=number,HoldoutMonths=Int64.Type,
            IsSelected=logical,MeetsMAPETarget=logical], {
       {"Seasonal naive",NaiveMAE,NaiveMAPE,NaiveRMSE,Table.RowCount(B),Best="Seasonal naive",NaiveMAPE < 15},
       {"Holt linear smoothing",HoltMAE,HoltMAPE,HoltRMSE,Table.RowCount(B),Best="Holt linear smoothing",HoltMAPE < 15}})
in T
