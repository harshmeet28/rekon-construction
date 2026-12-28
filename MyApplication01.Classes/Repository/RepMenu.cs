using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;

namespace MyApplication01.Classes.Repository
{
    public class MenuItemDto
    {
        public int MenuId { get; set; }
        public string MenuName { get; set; }
        public string Url { get; set; }
        public string IconKey { get; set; }
        public string MatchUrls { get; set; }
    }

    public class MenuSectionDto
    {
        public string SectionGroup { get; set; }
        public string SectionLabel { get; set; }
        public List<MenuItemDto> Items { get; set; } = new List<MenuItemDto>();
    }

    public class RepMenu
    {
        private const string Filename = "RepMenu.cs";

        public static List<MenuSectionDto> GetGroupedMenus(string roleName)
        {
            List<MenuSectionDto> sections = new List<MenuSectionDto>();
            if (string.IsNullOrWhiteSpace(roleName))
                return sections;

            try
            {
                AppMenu menu = new AppMenu { RoleName = roleName.Trim() };
                DataTable dt = menu.GetListByRole();
                if (dt == null || dt.Rows.Count == 0)
                    return sections;

                Dictionary<string, MenuSectionDto> map =
                    new Dictionary<string, MenuSectionDto>(StringComparer.OrdinalIgnoreCase);

                foreach (DataRow row in dt.Rows)
                {
                    string group = Convert.ToString(row["SectionGroup"]) ?? "Main";
                    if (!map.TryGetValue(group, out MenuSectionDto section))
                    {
                        section = new MenuSectionDto
                        {
                            SectionGroup = group,
                            SectionLabel = GetSectionLabel(group)
                        };
                        map[group] = section;
                        sections.Add(section);
                    }

                    section.Items.Add(new MenuItemDto
                    {
                        MenuId = Convert.ToInt32(row["MenuId"]),
                        MenuName = Convert.ToString(row["MenuName"]) ?? string.Empty,
                        Url = Convert.ToString(row["Url"]) ?? "#",
                        IconKey = Convert.ToString(row["IconKey"]) ?? "grid",
                        MatchUrls = row["MatchUrls"] == DBNull.Value
                            ? string.Empty
                            : Convert.ToString(row["MatchUrls"])
                    });
                }
            }
            catch (Exception ex)
            {
                new ClsException(Filename, "GetGroupedMenus", ex);
            }

            return sections;
        }

        public static bool IsUrlActive(string currentAppRelativePath, string itemUrl, string matchUrls)
        {
            string current = NormalizeAppPath(currentAppRelativePath);
            if (string.IsNullOrEmpty(current))
                return false;

            if (string.Equals(current, NormalizeAppPath(itemUrl), StringComparison.OrdinalIgnoreCase))
                return true;

            if (!string.IsNullOrWhiteSpace(matchUrls))
            {
                return matchUrls
                    .Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries)
                    .Select(NormalizeAppPath)
                    .Any(p => string.Equals(current, p, StringComparison.OrdinalIgnoreCase));
            }

            return false;
        }

        private static string GetSectionLabel(string group)
        {
            if (string.Equals(group, "System", StringComparison.OrdinalIgnoreCase))
                return "Developer & System";

            return group;
        }

        private static string NormalizeAppPath(string rawPath)
        {
            string path = (rawPath ?? string.Empty).Trim();
            int queryIndex = path.IndexOf('?');
            if (queryIndex >= 0)
                path = path.Substring(0, queryIndex);

            return path.TrimEnd('/').ToLowerInvariant();
        }
    }
}