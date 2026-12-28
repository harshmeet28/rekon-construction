using System;
using System.Collections.Generic;
using System.Data;
using System.Web.UI;
using MyApplication01.Classes;

namespace MyApplication01
{
    public class ProjectCardItem
    {
        public string ProjectName { get; set; }
        public string Category { get; set; }
        public string Description { get; set; }
        public string Location { get; set; }
        public string Year { get; set; }
        public string ImageUrl { get; set; }
        public string FallbackImageUrl { get; set; }
    }

    public partial class Projects : Page
    {
        // Only verified image URLs already present in this solution
        private static readonly string[] FallbackPool =
        {
            "https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?auto=format&fit=crop&w=900&q=85",
            "https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?auto=format&fit=crop&w=900&q=85",
            "https://images.unsplash.com/photo-1511818966892-d7d671e672a2?auto=format&fit=crop&w=900&q=85",
            "https://images.unsplash.com/photo-1541888946425-d81bb19240f5?auto=format&fit=crop&w=1100&q=85",
            "https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=900&q=80"
        };

        private static readonly Dictionary<string, string> DefaultCategoryNames =
            new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase)
            {
                { "1", "Residential" },
                { "2", "Commercial" },
                { "3", "Industrial" },
                { "4", "Infrastructure" }
            };

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                BindProjects();
            }
        }

        private void BindProjects()
        {
            try
            {
                // 1. Pull real images (and CategoryId -> CategoryName if present) from Architecture Store
                List<string> storeImages;
                Dictionary<string, List<string>> storeImagesByCategory;
                Dictionary<string, string> categoryNamesById;
                LoadArchitectureStoreLookups(out storeImages, out storeImagesByCategory, out categoryNamesById);

                // Build combined pool: Architecture Store images first, then existing local fallback URLs
                List<string> masterPool = new List<string>();
                HashSet<string> poolSet = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
                foreach (string url in storeImages)
                {
                    if (poolSet.Add(url))
                        masterPool.Add(url);
                }
                foreach (string url in FallbackPool)
                {
                    if (poolSet.Add(url))
                        masterPool.Add(url);
                }

                // 2. Load projects for the public portfolio
                AddProject obj = new AddProject
                {
                    CheckActive = 1,
                    CheckDelete = 0,
                    Skip = 0,
                    Take = 24
                };

                DataTable dt = obj.GetList();
                List<ProjectCardItem> items = new List<ProjectCardItem>();
                HashSet<string> usedImages = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

                if (dt != null && dt.Rows.Count > 0)
                {
                    for (int i = 0; i < dt.Rows.Count; i++)
                    {
                        DataRow row = dt.Rows[i];

                        string rawCategory = ReadFirst(row, "Construction", "Category", "CategoryName", "CategoryId", "ProjectType", "Sector");
                        string categoryLabel = ResolveCategoryLabel(rawCategory, categoryNamesById);

                        List<string> preferredImages = null;
                        storeImagesByCategory.TryGetValue(categoryLabel, out preferredImages);

                        // Assign a distinct store/fallback image for this card
                        string cardFallback = PickDistinctImage(preferredImages, masterPool, usedImages, i);

                        string rawImage = ReadFirst(
                            row,
                            string.Empty,
                            "ImageUrl", "ImagePath", "ThumbnailUrl", "PhotoUrl",
                            "ProjectImage", "CoverImage", "BannerUrl", "BannerImage",
                            "ImgUrl", "Image", "Photo");

                        string resolvedOwnImage = ResolveSafeUrl(rawImage);
                        bool useOwnImage = !string.IsNullOrEmpty(resolvedOwnImage) && !usedImages.Contains(resolvedOwnImage);

                        string finalImage = useOwnImage ? resolvedOwnImage : cardFallback;
                        usedImages.Add(finalImage);

                        items.Add(new ProjectCardItem
                        {
                            ProjectName = ReadFirst(row, "REKON Project", "ProjectName", "Title", "Name"),
                            Category = categoryLabel,
                            Description = ReadFirst(row, string.Empty, "Description", "ShortDescription", "Summary", "Details"),
                            Location = ReadFirst(row, "India", "Location", "City", "LocationScope", "Address"),
                            Year = ReadYear(
                                row,
                                "Year", "CompletionYear", "ProjectYear", "CompletedYear",
                                "LaunchYear", "ProjectDate", "CompletedOn", "CompletionDate",
                                "EndDate", "StartDate", "CreatedAt", "CreatedOn", "CreatedDate", "AddedOn"),
                            ImageUrl = finalImage,
                            FallbackImageUrl = cardFallback
                        });
                    }
                }

                bool hasRows = items.Count > 0;
                rptProjects.DataSource = hasRows ? items : null;
                rptProjects.DataBind();
                rptProjects.Visible = hasRows;
                pnlNoProjects.Visible = !hasRows;
            }
            catch (Exception ex)
            {
                new ClsException("Projects.aspx.cs", "BindProjects", ex);
                rptProjects.DataSource = null;
                rptProjects.DataBind();
                rptProjects.Visible = false;
                pnlNoProjects.Visible = true;
            }
        }

        private void LoadArchitectureStoreLookups(
            out List<string> storeImages,
            out Dictionary<string, List<string>> storeImagesByCategory,
            out Dictionary<string, string> categoryNamesById)
        {
            storeImages = new List<string>();
            storeImagesByCategory = new Dictionary<string, List<string>>(StringComparer.OrdinalIgnoreCase);
            categoryNamesById = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);

            try
            {
                DataTable dtStore = new PortalData().GetArchitectureProjects();
                if (dtStore == null || dtStore.Rows.Count == 0)
                    return;

                bool hasImg = dtStore.Columns.Contains("ImageUrl");
                bool hasCatName = dtStore.Columns.Contains("CategoryName");
                bool hasCatId = dtStore.Columns.Contains("CategoryId");

                HashSet<string> seenStoreUrls = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

                foreach (DataRow r in dtStore.Rows)
                {
                    string catName = hasCatName && r["CategoryName"] != DBNull.Value
                        ? Convert.ToString(r["CategoryName"]).Trim()
                        : string.Empty;

                    if (hasCatId && r["CategoryId"] != DBNull.Value && !string.IsNullOrEmpty(catName))
                    {
                        string catId = Convert.ToString(r["CategoryId"]).Trim();
                        if (!string.IsNullOrEmpty(catId) && !categoryNamesById.ContainsKey(catId))
                            categoryNamesById[catId] = catName;
                    }

                    if (!hasImg || r["ImageUrl"] == DBNull.Value)
                        continue;

                    string resolved = ResolveSafeUrl(Convert.ToString(r["ImageUrl"]));
                    if (string.IsNullOrEmpty(resolved))
                        continue;

                    if (seenStoreUrls.Add(resolved))
                        storeImages.Add(resolved);

                    if (!string.IsNullOrEmpty(catName))
                    {
                        List<string> catList;
                        if (!storeImagesByCategory.TryGetValue(catName, out catList))
                        {
                            catList = new List<string>();
                            storeImagesByCategory[catName] = catList;
                        }
                        if (!catList.Contains(resolved))
                            catList.Add(resolved);
                    }
                }
            }
            catch (Exception ex)
            {
                new ClsException("Projects.aspx.cs", "LoadArchitectureStoreLookups", ex);
            }
        }

        private static string ResolveCategoryLabel(string rawCategory, Dictionary<string, string> categoryNamesById)
        {
            if (string.IsNullOrWhiteSpace(rawCategory))
                return "Construction";

            string clean = rawCategory.Trim();
            string mapped;
            if (categoryNamesById.TryGetValue(clean, out mapped))
                return mapped;

            if (DefaultCategoryNames.TryGetValue(clean, out mapped))
                return mapped;

            return clean;
        }

        private static string PickDistinctImage(
            List<string> preferredImages,
            List<string> masterPool,
            HashSet<string> usedImages,
            int rowIndex)
        {
            if (preferredImages != null)
            {
                foreach (string url in preferredImages)
                {
                    if (!usedImages.Contains(url))
                        return url;
                }
            }

            foreach (string url in masterPool)
            {
                if (!usedImages.Contains(url))
                    return url;
            }

            if (preferredImages != null && preferredImages.Count > 0)
                return preferredImages[rowIndex % preferredImages.Count];

            return masterPool[rowIndex % masterPool.Count];
        }

        protected string ResolveProjectImage(object imageUrl, object fallbackUrl)
        {
            string resolved = ResolveSafeUrl(Convert.ToString(imageUrl));
            if (!string.IsNullOrEmpty(resolved))
                return resolved;

            string fallback = ResolveSafeUrl(Convert.ToString(fallbackUrl));
            return string.IsNullOrEmpty(fallback) ? FallbackPool[0] : fallback;
        }

        private string ResolveSafeUrl(string raw)
        {
            string url = raw == null ? string.Empty : raw.Trim();
            if (string.IsNullOrEmpty(url))
                return string.Empty;

            bool isHttp = url.StartsWith("http://", StringComparison.OrdinalIgnoreCase)
                       || url.StartsWith("https://", StringComparison.OrdinalIgnoreCase);

            // Reject unexpected URI schemes such as javascript: or data:
            if (!isHttp && url.Contains(":"))
                return string.Empty;

            return isHttp ? url : ResolveUrl(url);
        }

        private static string ReadFirst(DataRow row, string fallback, params string[] candidates)
        {
            foreach (string col in candidates)
            {
                if (row.Table.Columns.Contains(col) && row[col] != DBNull.Value)
                {
                    string val = Convert.ToString(row[col]).Trim();
                    if (!string.IsNullOrEmpty(val))
                        return val;
                }
            }
            return fallback;
        }

        private static string ReadYear(DataRow row, params string[] candidates)
        {
            foreach (string col in candidates)
            {
                if (!row.Table.Columns.Contains(col) || row[col] == DBNull.Value)
                    continue;

                if (row[col] is DateTime)
                    return ((DateTime)row[col]).Year.ToString();

                string val = Convert.ToString(row[col]).Trim();
                if (!string.IsNullOrEmpty(val))
                    return val;
            }
            return "-";
        }
    }
}