let
    // Public source; series is percentage points, e.g. 2.5 means 2.5%, not 250%.
    // Historical cutoff aligns with the uploaded group report (Nov 2026 submission).
    Raw = Csv.Document(Web.Contents("https://raw.githubusercontent.com/hiring-lab/ai-tracker/main/AI_posting.csv"),
        [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Promoted = Table.PromoteHeaders(Raw, [PromoteAllScalars=true]),
    Typed = Table.TransformColumnTypes(Promoted,
        {{"date", type date}, {"jobcountry", type text}, {"AI_share_postings", type number}}, "en-US"),
    Cutoff = Table.SelectRows(Typed, each [date] <> null and [date] <= #date(2026,10,31)),
    Clean = Table.SelectRows(Cutoff, each [jobcountry] <> null and [AI_share_postings] <> null),
    AddMonth = Table.AddColumn(Clean, "MonthStart", each Date.StartOfMonth([date]), type date),
    AddYear = Table.AddColumn(AddMonth, "Year", each Date.Year([date]), Int64.Type),
    AddMonthNumber = Table.AddColumn(AddYear, "MonthNumber", each Date.Month([date]), Int64.Type)
in AddMonthNumber
