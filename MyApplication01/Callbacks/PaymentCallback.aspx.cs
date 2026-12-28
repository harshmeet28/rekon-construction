using System;
using System.Configuration;
using System.IO;
using System.Web;
using System.Web.Script.Serialization;
using System.Web.UI;
using MyApplication01.Classes.Repository;

namespace MyApplication01.Callbacks
{
    public partial class PaymentCallback : Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            Response.ContentType = "application/json";
            Response.TrySkipIisCustomErrors = true;

            if (!string.Equals(Request.HttpMethod, "POST", StringComparison.OrdinalIgnoreCase))
            {
                WriteJson(405, new { Accepted = false, Message = "Only POST requests are accepted." });
                return;
            }

            byte[] rawBody = ReadRawRequestBytes(Request);
            string signature = Request.Headers["X-Razorpay-Signature"];
            string eventId = Request.Headers["X-Razorpay-Event-Id"];
            string webhookSecret = ConfigurationManager.AppSettings["RazorpayWebhookSecret"];

            WebhookProcessResultDto result = RepOrders.ProcessRazorpayWebhook(
                rawBody,
                signature,
                eventId,
                webhookSecret);

            WriteJson(result.HttpStatusCode, result);
        }

        private static byte[] ReadRawRequestBytes(HttpRequest request)
        {
            if (request.InputStream == null)
                return new byte[0];

            request.InputStream.Position = 0;
            using (MemoryStream ms = new MemoryStream())
            {
                request.InputStream.CopyTo(ms);
                return ms.ToArray();
            }
        }

        private void WriteJson(int statusCode, object payload)
        {
            Response.StatusCode = statusCode;
            Response.ClearContent();
            JavaScriptSerializer js = new JavaScriptSerializer();
            Response.Write(js.Serialize(payload));
            Context.ApplicationInstance.CompleteRequest();
        }
    }
}