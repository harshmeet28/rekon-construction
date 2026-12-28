using System;
using System.Collections.Generic;
using System.Net;
using System.Text;
using System.Web.Script.Serialization;

namespace MyApplication01.Classes
{
    public class DummyApiService
    {
        private const string BaseUrl = "https://jsonplaceholder.typicode.com/posts";

        public DummyApiResponse GetPosts(string userIdFilter, string searchKeyword, int maxItems)
        {
            DummyApiResponse response = new DummyApiResponse();

            if (maxItems <= 0 || maxItems > 100)
                maxItems = 10;

            string targetUrl = BaseUrl;
            int parsedUserId;
            if (!string.IsNullOrWhiteSpace(userIdFilter) && int.TryParse(userIdFilter.Trim(), out parsedUserId))
            {
                targetUrl = BaseUrl + "?userId=" + parsedUserId;
            }

            response.SourceUrl = targetUrl;

            try
            {
                // Required in .NET Framework for HTTPS endpoints
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                string rawJson;
                using (WebClient client = new WebClient())
                {
                    client.Encoding = Encoding.UTF8;
                    client.Headers[HttpRequestHeader.Accept] = "application/json";
                    rawJson = client.DownloadString(targetUrl);
                }

                JavaScriptSerializer serializer = new JavaScriptSerializer
                {
                    MaxJsonLength = int.MaxValue
                };

                List<DummyPost> apiList = serializer.Deserialize<List<DummyPost>>(rawJson) ?? new List<DummyPost>();

                string keyword = (searchKeyword ?? string.Empty).Trim();
                List<DummyPost> filteredList = new List<DummyPost>();
                StringBuilder sb = new StringBuilder();

                // Backend loop over the API list response
                foreach (DummyPost item in apiList)
                {
                    if (!string.IsNullOrEmpty(keyword))
                    {
                        bool matchTitle = item.title != null &&
                            item.title.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0;
                        bool matchBody = item.body != null &&
                            item.body.IndexOf(keyword, StringComparison.OrdinalIgnoreCase) >= 0;

                        if (!matchTitle && !matchBody)
                            continue;
                    }

                    filteredList.Add(item);

                    sb.AppendLine($"#{item.id} (User {item.userId}) - {item.title}");
                    sb.AppendLine($"   {item.body.Replace("\n", " ")}");
                    sb.AppendLine(new string('-', 60));

                    if (filteredList.Count >= maxItems)
                        break;
                }

                response.Success = true;
                response.Items = filteredList;
                response.TotalCount = filteredList.Count;
                response.FormattedText = filteredList.Count > 0
                    ? sb.ToString()
                    : "No records matched your filter.";
                response.Message = $"Fetched {filteredList.Count} item(s) successfully.";
            }
            catch (WebException ex)
            {
                response.Success = false;
                response.Message = "Failed to reach external API: " + ex.Message;
            }
            catch (Exception ex)
            {
                response.Success = false;
                response.Message = "Unexpected error: " + ex.Message;
            }

            return response;
        }

        public DummyCreatePostResponse CreatePost(int userId, string title, string body)
        {
            DummyCreatePostResponse response = new DummyCreatePostResponse();

            if (userId <= 0)
                userId = 1;

            if (string.IsNullOrWhiteSpace(title) || string.IsNullOrWhiteSpace(body))
            {
                response.Success = false;
                response.Message = "Title and Body are required.";
                return response;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                JavaScriptSerializer serializer = new JavaScriptSerializer();

                // 1. Build the C# request object and convert it to a JSON string
                DummyCreatePostRequest payload = new DummyCreatePostRequest
                {
                    userId = userId,
                    title = title.Trim(),
                    body = body.Trim()
                };
                string jsonPayload = serializer.Serialize(payload);

                // 2. Hit the external API with HTTP POST
                string rawResponse;
                using (WebClient client = new WebClient())
                {
                    client.Encoding = Encoding.UTF8;
                    client.Headers[HttpRequestHeader.ContentType] = "application/json; charset=utf-8";
                    client.Headers[HttpRequestHeader.Accept] = "application/json";
                    rawResponse = client.UploadString(BaseUrl, "POST", jsonPayload);
                }

                // 3. Convert the returned JSON back into a DummyPost object
                DummyPost created = serializer.Deserialize<DummyPost>(rawResponse);

                response.Success = true;
                response.CreatedPost = created;
                response.RawJson = rawResponse;
                response.Message = $"POST succeeded! External API created Post ID #{created.id}.";
            }
            catch (WebException ex)
            {
                response.Success = false;
                response.Message = "POST API failed: " + ex.Message;
            }
            catch (Exception ex)
            {
                response.Success = false;
                response.Message = "Unexpected error: " + ex.Message;
            }

            return response;
        }

        public DummyUpdatePostResponse UpdatePost(int id, int userId, string title, string body)
        {
            DummyUpdatePostResponse response = new DummyUpdatePostResponse();

            if (id <= 0)
            {
                response.Success = false;
                response.Message = "Invalid Post ID.";
                return response;
            }

            if (string.IsNullOrWhiteSpace(title) || string.IsNullOrWhiteSpace(body))
            {
                response.Success = false;
                response.Message = "Title and Body are required.";
                return response;
            }

            if (userId <= 0)
                userId = 1;

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                JavaScriptSerializer serializer = new JavaScriptSerializer();

                // JSONPlaceholder only accepts PUT for IDs 1-100; route >100 to /posts/1 then restore real ID
                int remoteId = id > 100 ? 1 : id;
                string targetUrl = BaseUrl + "/" + remoteId;

                DummyUpdatePostRequest payload = new DummyUpdatePostRequest
                {
                    id = remoteId,
                    userId = userId,
                    title = title.Trim(),
                    body = body.Trim()
                };
                string jsonPayload = serializer.Serialize(payload);

                string rawResponse;
                using (WebClient client = new WebClient())
                {
                    client.Encoding = Encoding.UTF8;
                    client.Headers[HttpRequestHeader.ContentType] = "application/json; charset=utf-8";
                    client.Headers[HttpRequestHeader.Accept] = "application/json";
                    rawResponse = client.UploadString(targetUrl, "PUT", jsonPayload);
                }

                DummyPost updated = serializer.Deserialize<DummyPost>(rawResponse) ?? new DummyPost();
                updated.id = id;
                updated.userId = userId;
                updated.title = title.Trim();
                updated.body = body.Trim();

                response.Success = true;
                response.UpdatedPost = updated;
                response.RawJson = rawResponse;
                response.Message = $"PUT succeeded! Post #{id} updated.";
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

        public DummyDeletePostResponse DeletePost(int id)
        {
            DummyDeletePostResponse response = new DummyDeletePostResponse
            {
                DeletedId = id
            };

            if (id <= 0)
            {
                response.Success = false;
                response.Message = "Invalid Post ID.";
                return response;
            }

            try
            {
                ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;

                string targetUrl = BaseUrl + "/" + id;
                HttpWebRequest request = (HttpWebRequest)WebRequest.Create(targetUrl);
                request.Method = "DELETE";
                request.Accept = "application/json";

                using (HttpWebResponse httpResponse = (HttpWebResponse)request.GetResponse())
                {
                    int statusCode = (int)httpResponse.StatusCode;
                    if (statusCode >= 200 && statusCode < 300)
                    {
                        response.Success = true;
                        response.Message = $"DELETE succeeded! Post #{id} removed (HTTP {statusCode}).";
                    }
                    else
                    {
                        response.Success = false;
                        response.Message = $"External API returned HTTP {statusCode}.";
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