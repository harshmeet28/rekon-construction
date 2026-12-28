using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;

namespace MyApplication01.Classes
{
    // Maps each JSON object returned by https://jsonplaceholder.typicode.com/posts
    public class DummyPost
    {
        public int userId { get; set; }
        public int id { get; set; }
        public string title { get; set; }
        public string body { get; set; }
    }

    // Proper structured response returned from the service class and WebMethod to AJAX
    public class DummyApiResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public int TotalCount { get; set; }
        public string SourceUrl { get; set; }
        public string FormattedText { get; set; }
        public List<DummyPost> Items { get; set; }

        public DummyApiResponse()
        {
            Items = new List<DummyPost>();
        }

    }

    // Data we send IN the POST body to https://jsonplaceholder.typicode.com/posts
    public class DummyCreatePostRequest
    {
        public int userId { get; set; }
        public string title { get; set; }
        public string body { get; set; }
    }

    // Response returned from C# back to AJAX after the external POST finishes
    public class DummyCreatePostResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public string RawJson { get; set; }
        public DummyPost CreatedPost { get; set; }
    }

    // Data sent in the HTTP PUT body to https://jsonplaceholder.typicode.com/posts/{id}
    public class DummyUpdatePostRequest
    {
        public int id { get; set; }
        public int userId { get; set; }
        public string title { get; set; }
        public string body { get; set; }
    }

    // Response returned from C# to AJAX after HTTP PUT
    public class DummyUpdatePostResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public string RawJson { get; set; }
        public DummyPost UpdatedPost { get; set; }
    }

    // Response returned from C# to AJAX after HTTP DELETE
    public class DummyDeletePostResponse
    {
        public bool Success { get; set; }
        public string Message { get; set; }
        public int DeletedId { get; set; }
    }
}