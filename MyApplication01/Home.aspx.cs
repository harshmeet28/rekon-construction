using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using MyApplication01.Classes;

namespace MyApplication01
{
    public class HomeProjectCard
    {
        public string Title { get; set; }
        public string Category { get; set; }
        public string Meta { get; set; }
        public string Description { get; set; }
        public string ImageUrl { get; set; }
    }

    public partial class _Default : Page
    {
        protected const string FallbackProjectImage =
            "https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=900&q=85";

        protected List<HomeProjectCard> FeaturedProjects { get; private set; } = new List<HomeProjectCard>();

        protected void Page_Load(object sender, EventArgs e)
        {
            LoadFeaturedProjects();
        }

        private void LoadFeaturedProjects()
        {
            try
            {
                AddProject obj = new AddProject
                {
                    CheckActive = 1,
                    CheckDelete = 0,
                    Skip = 0,
                    Take = 3
                };

                DataTable dt = obj.GetList();
                if (dt != null && dt.Rows.Count > 0)
                {
                    foreach (DataRow r in dt.Rows)
                    {
                        string location = ReadStr(r, "Location");
                        string year = ReadStr(r, "Year");
                        string meta = BuildMeta(location, year);

                        FeaturedProjects.Add(new HomeProjectCard
                        {
                            Title = ReadStr(r, "ProjectName", "Featured Project"),
                            Category = ReadStr(r, "Category", "Construction"),
                            Meta = meta,
                            Description = Truncate(ReadStr(r, "Description"), 135),
                            ImageUrl = ResolveSafeImageUrl(ReadStr(r, "ImageUrl"))
                        });
                    }
                    return;
                }
            }
            catch (Exception ex)
            {
                new ClsException("Home.aspx.cs", "LoadFeaturedProjects", ex);
            }

            // Graceful fallback showcase if no active database projects exist yet
            FeaturedProjects.Add(new HomeProjectCard
            {
                Title = "Meridian Business Towers",
                Category = "Commercial",
                Meta = "Chandigarh, Punjab \u2022 Completed 2024",
                Description = "Grade-A corporate complex integrating energy-efficient glazing, modular office plates, and multi-level parking.",
                ImageUrl = "https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=900&q=85"
            });
            FeaturedProjects.Add(new HomeProjectCard
            {
                Title = "Emerald Heights Residences",
                Category = "Residential",
                Meta = "Mohali, Punjab \u2022 Completed 2023",
                Description = "Contemporary gated residential enclave featuring landscaped green courts, earthquake-resistant framing, and clubhouse amenities.",
                ImageUrl = "https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=900&q=85"
            });
            FeaturedProjects.Add(new HomeProjectCard
            {
                Title = "Vertex Industrial Park",
                Category = "Industrial",
                Meta = "Ludhiana, Punjab \u2022 Completed 2022",
                Description = "High-bay manufacturing and warehousing campus engineered for heavy logistics throughput and uninterrupted utilities.",
                ImageUrl = "https://images.unsplash.com/photo-1511818966892-d7d671e672a2?auto=format&fit=crop&w=900&q=85"
            });
        }

        private string ResolveSafeImageUrl(string raw)
        {
            if (string.IsNullOrWhiteSpace(raw))
                return FallbackProjectImage;

            string trimmed = raw.Trim();
            bool isHttp = trimmed.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
                       || trimmed.StartsWith("https://", StringComparison.OrdinalIgnoreCase);

            if (!isHttp && trimmed.Contains(":"))
                return FallbackProjectImage;

            return isHttp ? trimmed : ResolveUrl(trimmed);
        }

        private static string BuildMeta(string location, string year)
        {
            if (!string.IsNullOrEmpty(location) && !string.IsNullOrEmpty(year))
                return location + " \u2022 " + year;
            if (!string.IsNullOrEmpty(location))
                return location;
            if (!string.IsNullOrEmpty(year))
                return year;
            return "REKON Portfolio";
        }

        private static string ReadStr(DataRow r, string col, string fallback = "")
        {
            if (!r.Table.Columns.Contains(col) || r[col] == DBNull.Value)
                return fallback;

            string val = Convert.ToString(r[col]);
            return string.IsNullOrWhiteSpace(val) ? fallback : val.Trim();
        }

        private static string Truncate(string text, int maxLen)
        {
            if (string.IsNullOrEmpty(text) || text.Length <= maxLen)
                return text;
            return text.Substring(0, maxLen).TrimEnd() + "...";
        }
    }
}