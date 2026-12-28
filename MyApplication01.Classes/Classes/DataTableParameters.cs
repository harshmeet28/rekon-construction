using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Web.SessionState;
using Newtonsoft.Json.Linq;

namespace MyApplication01.Classes.Classes
{
    public class DataTableParameters
    {
        public Dictionary<int, DataTableColumn> Columns;
        public int Draw;
        public int Length;
        public Dictionary<int, DataTableOrder> Order;
        public bool SearchRegex;
        public string SearchValue;
        public int Start;

        private DataTableParameters() { }

        public static DataTableParameters Get(object input)
        {
            return Get(JObject.FromObject(input));
        }

        public static DataTableParameters Get(JToken input)
        {
            string rawSearch = (string)input["search"]?["value"] ?? "";
            return new DataTableParameters
            {
                Columns = DataTableColumn.Get(input),
                Order = DataTableOrder.Get(input),
                Draw = (int?)input["draw"] ?? 1,
                Start = (int?)input["start"] ?? 0,
                Length = (int?)input["length"] ?? 10,
                SearchValue = new string(
                    rawSearch.Where(c => char.IsLetterOrDigit(c) || char.IsWhiteSpace(c) || c == '-').ToArray()),
                SearchRegex = (bool?)input["search"]?["regex"] ?? false
            };
        }

        public class DataTableColumn
        {
            public int Data;
            public string Name;
            public bool Orderable;
            public bool Searchable;
            public bool SearchRegex;
            public string SearchValue;

            private DataTableColumn() { }
            public static Dictionary<int, DataTableColumn> Get(JToken input)
            {
                var dict = new Dictionary<int, DataTableColumn>();
                JArray cols = input["columns"] as JArray;
                if (cols == null) return dict;

                int index = 0;
                foreach (JToken col in cols)
                {
                    int colData = (col["data"] != null && col["data"].Type == JTokenType.Integer) ? (int)col["data"] : index;
                    string rawName = (string)col["name"] ?? "";
                    string rawColSearch = (string)col["search"]?["value"] ?? "";

                    dict[colData] = new DataTableColumn
                    {
                        Data = colData,
                        Name = new string(rawName.Where(c => char.IsLetterOrDigit(c) || char.IsWhiteSpace(c) || c == '-').ToArray()),
                        Searchable = (bool?)col["searchable"] ?? false,
                        Orderable = (bool?)col["orderable"] ?? false,
                        SearchValue = new string(rawColSearch.Where(c => char.IsLetterOrDigit(c) || char.IsWhiteSpace(c) || c == '-').ToArray()),
                        SearchRegex = (bool?)col["search"]?["regex"] ?? false
                    };
                    index++;
                }
                return dict;
            }
        }

        public class DataTableOrder
        {
            public int Column;
            public string Direction;
            private DataTableOrder() { }

            public static Dictionary<int, DataTableOrder> Get(JToken input)
            {
                var dict = new Dictionary<int, DataTableOrder>();
                JArray orders = input["order"] as JArray;
                if (orders == null) return dict;

                foreach (JToken ord in orders)
                {
                    int colIdx = (int?)ord["column"] ?? 0;
                    string dir = (string)ord["dir"] ?? "asc";
                    dict[colIdx] = new DataTableOrder
                    {
                        Column = colIdx,
                        Direction = dir.StartsWith("desc", StringComparison.OrdinalIgnoreCase) ? "DESC" : "ASC"
                    };
                }
                return dict;
            }
        }
    }
}
