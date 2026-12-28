using System;
using System.Collections;
using System.Data;

namespace MyApplication01.Classes
{
    public class AppMenu
    {
        private const string Filename = "AppMenu.cs";

        public int MenuId { get; set; }
        public int? ParentMenuId { get; set; }
        public string SectionGroup { get; set; }
        public string MenuName { get; set; }
        public string Url { get; set; }
        public string IconKey { get; set; }
        public string MatchUrls { get; set; }
        public int SortOrder { get; set; }
        public string RoleName { get; set; }

        public DataTable GetListByRole()
        {
            try
            {
                clsData db = new clsData();
                // IMPORTANT: NO "@" prefix because clsData prepends "@" automatically.
                Hashtable ht = new Hashtable
                {
                    { "RoleName", (RoleName ?? string.Empty).Trim() }
                };

                return db.GetDataFromStoredProcedure("dbo.sp_GetMenusByRole", ht);
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetListByRole", ex);
                return new DataTable();
            }
        }
    }
}