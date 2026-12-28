using System;
using System.Collections.Generic;
using System.Configuration;
using System.Globalization;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;
using System.IO;
using System.Web.Hosting;

namespace MyApplication01.Classes
{
    public class DummyUserService
    {
        private const string BaseUrl = "https://dummyjson.com/users";

        private static readonly object CacheFileLock = new object();

        // Prevents waiting 100 seconds when internet is turned off
        private class TimedWebClient : WebClient
        {
            private readonly int _timeoutMs;

            public TimedWebClient(int timeoutMs = 5000)
            {
                _timeoutMs = timeoutMs;
            }

            protected override WebRequest GetWebRequest(Uri address)
            {
                WebRequest request = base.GetWebRequest(address);
                if (request != null)
                {
                    request.Timeout = _timeoutMs;
                }
                return request;
            }
        }

        private string GetCacheFilePath()
        {
            return HostingEnvironment.MapPath("~/App_Data/users_cache.txt");
        }

        private void SaveJsonToLocalFile(string rawJson)
        {
            string filePath = GetCacheFilePath();
            if (string.IsNullOrEmpty(filePath)) return;

            lock (CacheFileLock)
            {
                string folder = Path.GetDirectoryName(filePath);
                if (!Directory.Exists(folder))
                {
                    Directory.CreateDirectory(folder);
                }

                File.WriteAllText(filePath, rawJson, Encoding.UTF8);
            }
        }

        private DummyUserListResponse ReadUsersFromLocalFile(string keyword, int maxItems)
        {
            DummyUserListResponse response = new DummyUserListResponse
            {
                DataSource = "Local File (Offline)"
            };

            string filePath = GetCacheFilePath();

            if (string.IsNullOrEmpty(filePath) || !File.Exists(filePath))
            {
                response.Success = false;
                response.Message = "Internet is offline and no local cache file (App_Data/users_cache.txt) exists yet. Connect once to download data.";
                return response;
            }

            try
            {
                string cachedJson;
                lock (CacheFileLock)
                {
                    cachedJson = File.ReadAllText(filePath, Encoding.UTF8);
                }

                JavaScriptSerializer serializer = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
                DummyUsersRoot root = serializer.Deserialize<DummyUsersRoot>(cachedJson);

                List<DummyUser> filteredList = new List<DummyUser>();

                if (root != null && root.users != null)
                {
                    foreach (DummyUser u in root.users)
                    {
                        if (u.address == null) u.address = new DummyAddress();
                        if (u.address.coordinates == null) u.address.coordinates = new DummyCoordinates();
                        if (u.company == null) u.company = new DummyCompany();

                        if (!string.IsNullOrEmpty(keyword))
                        {
                            bool matchFirst = u.firstName != null && u.firstName.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0;
                            bool matchLast = u.lastName != null && u.lastName.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0;
                            bool matchCity = u.address.city != null && u.address.city.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0;
                            bool matchCompany = u.company.name != null && u.company.name.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0;

                            if (!matchFirst && !matchLast && !matchCity && !matchCompany)
                                continue;
                        }

                        filteredList.Add(u);

                        if (filteredList.Count >= maxItems)
                            break;
                    }
                }

                response.Success = true;
                response.Users = filteredList;
                response.TotalCount = filteredList.Count;
                response.Message = $"Offline mode: Loaded {filteredList.Count} user(s) from local file (App_Data/users_cache.txt).";
            }
            catch (Exception ex)
            {
                response.Success = false;
                response.Message = "Offline, and failed to read local cache file: " + ex.Message;
            }

            return response;
        }

        // 1. TWO-WAY GET: LIVE API FIRST -> SAVE TO TXT -> FALLBACK TO LOCAL TXT IF OFFLINE
        public DummyUserListResponse GetUsers(string searchKeyword, int maxItems)
        {
            DummyUserListResponse response = new DummyUserListResponse();

            if (maxItems <= 0 || maxItems > 50)
                maxItems = 15;

            string keyword = (searchKeyword ?? string.Empty).Trim();
            string targetUrl = string.IsNullOrEmpty(keyword)
                ? $"{BaseUrl}?limit={maxItems}"
                : $"{BaseUrl}/search?q={Uri.EscapeDataString(keyword)}&limit={maxItems}";

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                string rawJson;
                using (TimedWebClient client = new TimedWebClient(5000))
                {
                    client.Encoding = Encoding.UTF8;
                    client.Headers[HttpRequestHeader.Accept] = "application/json";
                    rawJson = client.DownloadString(targetUrl);
                }

                // Save JSON to local .txt file (avoid overwriting full cache with a narrow search unless file doesn't exist yet)
                string cachePath = GetCacheFilePath();
                if (string.IsNullOrEmpty(keyword) || (!string.IsNullOrEmpty(cachePath) && !File.Exists(cachePath)))
                {
                    SaveJsonToLocalFile(rawJson);
                }

                JavaScriptSerializer serializer = new JavaScriptSerializer { MaxJsonLength = int.MaxValue };
                DummyUsersRoot root = serializer.Deserialize<DummyUsersRoot>(rawJson);

                List<DummyUser> cleanList = new List<DummyUser>();

                if (root != null && root.users != null)
                {
                    foreach (DummyUser u in root.users)
                    {
                        if (u.address == null) u.address = new DummyAddress();
                        if (u.address.coordinates == null) u.address.coordinates = new DummyCoordinates();
                        if (u.company == null) u.company = new DummyCompany();

                        cleanList.Add(u);
                    }
                }

                response.Success = true;
                response.DataSource = "Live API";
                response.Users = cleanList;
                response.TotalCount = cleanList.Count;
                response.Message = $"Loaded {cleanList.Count} user(s) from Live API & saved to App_Data/users_cache.txt.";
                return response;
            }
            catch (WebException)
            {
                // Internet disabled, DNS unreachable, or API timed out -> read local .txt file
                return ReadUsersFromLocalFile(keyword, maxItems);
            }
            catch (Exception ex)
            {
                response.Success = false;
                response.Message = "Unexpected error: " + ex.Message;
                return response;
            }
        }


        // 2. SEND LAT & LNG TO GOOGLE MAPS API AND RETURN MAP EMBED RESPONSE
        public GoogleMapResponse GetGoogleMapData(double lat, double lng, string userName, string city)
        {
            GoogleMapResponse response = new GoogleMapResponse
            {
                Lat = lat,
                Lng = lng
            };

            string latStr = lat.ToString(CultureInfo.InvariantCulture);
            string lngStr = lng.ToString(CultureInfo.InvariantCulture);
            string apiKey = ConfigurationManager.AppSettings["GoogleMapsApiKey"];

            try
            {
                if (!string.IsNullOrWhiteSpace(apiKey))
                {
                    // Official Google Maps Embed API + Geocoding API when API key is configured
                    ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                    string geocodeUrl = $"https://maps.googleapis.com/maps/api/geocode/json?latlng={latStr},{lngStr}&key={Uri.EscapeDataString(apiKey)}";

                    using (WebClient client = new WebClient())
                    {
                        client.Encoding = Encoding.UTF8;
                        string geoJson = client.DownloadString(geocodeUrl);
                        JavaScriptSerializer serializer = new JavaScriptSerializer();
                        var geoObj = serializer.Deserialize<Dictionary<string, object>>(geoJson);

                        if (geoObj != null && geoObj.ContainsKey("results"))
                        {
                            var results = geoObj["results"] as System.Collections.ArrayList;
                            if (results != null && results.Count > 0)
                            {
                                var first = results[0] as Dictionary<string, object>;
                                if (first != null && first.ContainsKey("formatted_address"))
                                {
                                    response.ResolvedAddress = Convert.ToString(first["formatted_address"]);
                                }
                            }
                        }
                    }

                    response.MapEmbedUrl = $"https://www.google.com/maps/embed/v1/place?key={Uri.EscapeDataString(apiKey)}&q={latStr},{lngStr}&zoom=5";
                }
                else
                {
                    // Works immediately without a Google Cloud billing key
                    response.MapEmbedUrl = $"https://maps.google.com/maps?q={latStr},{lngStr}&z=4&output=embed";
                    response.ResolvedAddress = string.IsNullOrWhiteSpace(city)
                        ? $"Coordinates ({latStr}, {lngStr})"
                        : $"{city} ({latStr}, {lngStr})";
                }

                response.Success = true;
                response.Message = $"Showing map for {userName} at ({latStr}, {lngStr}).";
            }
            catch (Exception ex)
            {
                // Fallback to keyless Google Maps embed if Geocoding fails
                response.Success = true;
                response.MapEmbedUrl = $"https://maps.google.com/maps?q={latStr},{lngStr}&z=4&output=embed";
                response.ResolvedAddress = $"{city} ({latStr}, {lngStr})";
                response.Message = $"Map loaded with fallback ({ex.Message}).";
            }

            return response;
        }

        // 3. UPDATE USER (HTTP PUT)
        public DummyUserActionResponse UpdateUser(
            int id, string firstName, string lastName, int age,
            string gender, string city, string companyName, string title)
        {
            DummyUserActionResponse response = new DummyUserActionResponse { AffectedId = id };

            if (id <= 0 || string.IsNullOrWhiteSpace(firstName) || string.IsNullOrWhiteSpace(lastName))
            {
                response.Success = false;
                response.Message = "Valid ID, First Name, and Last Name are required.";
                return response;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                JavaScriptSerializer serializer = new JavaScriptSerializer();

                var payload = new
                {
                    firstName = firstName.Trim(),
                    lastName = lastName.Trim(),
                    age = age,
                    gender = (gender ?? "").Trim().ToLowerInvariant(),
                    address = new { city = (city ?? "").Trim() },
                    company = new
                    {
                        name = (companyName ?? "").Trim(),
                        title = (title ?? "").Trim()
                    }
                };

                string jsonPayload = serializer.Serialize(payload);
                string targetUrl = $"{BaseUrl}/{id}";
                string rawResponse;

                using (WebClient client = new WebClient())
                {
                    client.Encoding = Encoding.UTF8;
                    client.Headers[HttpRequestHeader.ContentType] = "application/json; charset=utf-8";
                    client.Headers[HttpRequestHeader.Accept] = "application/json";
                    rawResponse = client.UploadString(targetUrl, "PUT", jsonPayload);
                }

                DummyUser updated = serializer.Deserialize<DummyUser>(rawResponse) ?? new DummyUser();
                if (updated.address == null) updated.address = new DummyAddress();
                if (updated.company == null) updated.company = new DummyCompany();

                updated.id = id;
                updated.firstName = firstName.Trim();
                updated.lastName = lastName.Trim();
                updated.age = age;
                updated.gender = (gender ?? "").Trim();
                updated.address.city = (city ?? "").Trim();
                updated.company.name = (companyName ?? "").Trim();
                updated.company.title = (title ?? "").Trim();

                response.Success = true;
                response.User = updated;
                response.Message = $"PUT succeeded! User #{id} ({updated.firstName} {updated.lastName}) updated.";
            }
            catch (WebException ex)
            {
                response.Success = false;
                response.Message = "PUT API failed: " + ex.Message;
            }
            catch (Exception ex)
            {
                response.Success = false;
                response.Message = "Unexpected error: " + ex.Message;
            }

            return response;
        }

        // 4. DELETE USER (HTTP DELETE)
        public DummyUserActionResponse DeleteUser(int id)
        {
            DummyUserActionResponse response = new DummyUserActionResponse { AffectedId = id };

            if (id <= 0)
            {
                response.Success = false;
                response.Message = "Invalid User ID.";
                return response;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
                string targetUrl = $"{BaseUrl}/{id}";

                HttpWebRequest request = (HttpWebRequest)WebRequest.Create(targetUrl);
                request.Method = "DELETE";
                request.Accept = "application/json";

                using (HttpWebResponse httpResponse = (HttpWebResponse)request.GetResponse())
                {
                    int statusCode = (int)httpResponse.StatusCode;
                    if (statusCode >= 200 && statusCode < 300)
                    {
                        response.Success = true;
                        response.Message = $"DELETE succeeded! User #{id} removed (HTTP {statusCode}).";
                    }
                    else
                    {
                        response.Success = false;
                        response.Message = $"API returned HTTP {statusCode}.";
                    }
                }
            }
            catch (WebException ex)
            {
                response.Success = false;
                response.Message = "DELETE API failed: " + ex.Message;
            }
            catch (Exception ex)
            {
                response.Success = false;
                response.Message = "Unexpected error: " + ex.Message;
            }

            return response;
        }
    }
}