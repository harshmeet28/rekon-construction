using Newtonsoft.Json;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace MyApplication01.Classes.Classes
{
    [Serializable]
    public class DataTableResultSet
    {
        // Each inner List<string> represents one HTML table row (<tr>) of cell strings (<td>)
        public List<List<string>> data = new List<List<string>>();

        // Must echo back the exact draw number received in DataTableParameters synchronization counter which i send along with every ajax request example(1,2,3,4) and the server must send back the exact same number so the DataTable knows the response matches the latest request
        public int draw;

        // Total matching records after filters (used by DataTables to calculate page numbers)
        public int recordsFiltered;

        // Total records before filtering
        public int recordsTotal;

        public string ToJSON()
        {
            return JsonConvert.SerializeObject(this);
        }
    }

    [Serializable]
    public class DataTableResultError : DataTableResultSet
    {
        public string error;
    }
}