// Option A: offline aggregate files. Create parameter DataFolder as Text.
// Create blank query LoadAggregate; paste function in Advanced Editor.
(fileName as text) as table =>
let
    Source = Csv.Document(File.Contents(DataFolder & "\" & fileName), [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true])
in
    Headers

// Example separate query: Monthly (not part of the above function):
// let
//   Source = LoadAggregate("02_monthly_sales.csv"),
//   Typed = Table.TransformColumnTypes(Source,{{"month_start",type date},{"delivered_orders",Int64.Type},{"item_sales",Currency.Type},{"gross_profit",Currency.Type},{"delivered_order_value",Currency.Type}},"en-US"),
//   YearAdded = Table.AddColumn(Typed,"year",each Date.Year([month_start]),Int64.Type)
// in YearAdded

// Option B: Power BI Desktop MySQL connector (install Oracle Connector/NET).
// let
//   Source = MySQL.Database("localhost:3306","ecommerce_sales_portfolio",[ReturnSingleDatabase=true]),
//   Data = Source{[Schema="ecommerce_sales_portfolio",Item="v_order"]}[Data]
// in Data
// If Navigator uses different keys, select the view in UI. No passwords in M.
