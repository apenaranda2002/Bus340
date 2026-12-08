let
    US = Table.SelectRows(AI_Postings_All, each [jobcountry] = "US"),
    // A duplicate source date is averaged for an unambiguous daily value; the audit counts it separately.
    ByDate = Table.Group(US, {"date"}, {{"DailySharePct", each List.Average([AI_share_postings]), type number}}),
    AddMonth = Table.AddColumn(ByDate, "MonthStart", each Date.StartOfMonth([date]), type date),
    ByMonth = Table.Group(AddMonth, {"MonthStart"},
        {{"AISharePct", each List.Average([DailySharePct]), type number},
         {"DaysObserved", each Table.RowCount(_), Int64.Type}}),
    AddExpected = Table.AddColumn(ByMonth, "DaysExpected", each Date.DaysInMonth([MonthStart]), Int64.Type),
    AddComplete = Table.AddColumn(AddExpected, "IsComplete", each [DaysObserved] = [DaysExpected], type logical),
    AddYear = Table.AddColumn(AddComplete, "Year", each Date.Year([MonthStart]), Int64.Type),
    AddMonthNo = Table.AddColumn(AddYear, "MonthNumber", each Date.Month([MonthStart]), Int64.Type),
    AddMonthName = Table.AddColumn(AddMonthNo, "MonthName", each Date.MonthName([MonthStart]), type text)
in Table.Sort(AddMonthName, {{"MonthStart", Order.Ascending}})
