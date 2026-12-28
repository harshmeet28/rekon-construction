using System;
using System.Configuration;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;
using System.Web;
using Microsoft.IdentityModel.Tokens;

namespace MyApplication01.Classes
{
    public static class JwtTokenService
    {
        public const string CookieName = "REKON_JWT";

        private static string SecretKey => ConfigurationManager.AppSettings["JwtSecretKey"];
        private static string Issuer => ConfigurationManager.AppSettings["JwtIssuer"] ?? "REKON.Api";
        private static string Audience => ConfigurationManager.AppSettings["JwtAudience"] ?? "REKON.Users";
        private static int ExpiryMinutes
        {
            get
            {
                int mins;
                return int.TryParse(ConfigurationManager.AppSettings["JwtExpiryMinutes"], out mins) && mins > 0
                    ? mins
                    : 180;
            }
        }

        /// <summary>
        /// Generates a signed HS256 JWT containing UserId, FullName, Email, and Role.
        /// </summary>
        public static string GenerateToken(int userId, string fullName, string email, string role)
        {
            byte[] keyBytes = Encoding.UTF8.GetBytes(SecretKey);
            var securityKey = new SymmetricSecurityKey(keyBytes);
            var credentials = new SigningCredentials(securityKey, SecurityAlgorithms.HmacSha256);

            var claims = new[]
            {
                new Claim(ClaimTypes.NameIdentifier, userId.ToString()),
                new Claim(ClaimTypes.Name, fullName ?? ""),
                new Claim(ClaimTypes.Email, email ?? ""),
                new Claim(ClaimTypes.Role, role ?? "Customer"),
                new Claim(JwtRegisteredClaimNames.Jti, Guid.NewGuid().ToString("N"))
            };

            var token = new JwtSecurityToken(
                issuer: Issuer,
                audience: Audience,
                claims: claims,
                notBefore: DateTime.UtcNow,
                expires: DateTime.UtcNow.AddMinutes(ExpiryMinutes),
                signingCredentials: credentials
            );

            return new JwtSecurityTokenHandler().WriteToken(token);
        }

        /// <summary>
        /// Validates signature, issuer, audience, and expiry. Returns null if invalid or tampered.
        /// </summary>
        public static ClaimsPrincipal ValidateToken(string token)
        {
            if (string.IsNullOrWhiteSpace(token)) return null;

            try
            {
                byte[] keyBytes = Encoding.UTF8.GetBytes(SecretKey);
                var validationParams = new TokenValidationParameters
                {
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = new SymmetricSecurityKey(keyBytes),
                    ValidateIssuer = true,
                    ValidIssuer = Issuer,
                    ValidateAudience = true,
                    ValidAudience = Audience,
                    ValidateLifetime = true,
                    ClockSkew = TimeSpan.FromMinutes(1)
                };

                SecurityToken validatedToken;
                var handler = new JwtSecurityTokenHandler();
                return handler.ValidateToken(token, validationParams, out validatedToken);
            }
            catch
            {
                return null;
            }
        }

        /// <summary>
        /// Stores JWT in an HttpOnly cookie for seamless Web Forms + AJAX security.
        /// </summary>
        public static void SetAuthCookie(HttpResponse response, string token)
        {
            if (response == null || string.IsNullOrWhiteSpace(token)) return;

            var cookie = new HttpCookie(CookieName, token)
            {
                HttpOnly = true,
                Secure = HttpContext.Current != null && HttpContext.Current.Request.IsSecureConnection,
                Expires = DateTime.UtcNow.AddMinutes(ExpiryMinutes),
                Path = "/"
            };

            response.Cookies.Set(cookie);
        }

        /// <summary>
        /// Clears the JWT cookie on logout.
        /// </summary>
        public static void ClearAuthCookie(HttpResponse response)
        {
            if (response == null) return;

            var expired = new HttpCookie(CookieName, "")
            {
                HttpOnly = true,
                Expires = DateTime.UtcNow.AddDays(-1),
                Path = "/"
            };

            response.Cookies.Set(expired);
        }

        /// <summary>
        /// Reads verified ClaimsPrincipal from the current HTTP request (Bearer header or Cookie).
        /// </summary>
        public static ClaimsPrincipal GetCurrentPrincipal(HttpRequest request)
        {
            if (request == null) return null;

            string token = null;
            string authHeader = request.Headers["Authorization"];

            if (!string.IsNullOrWhiteSpace(authHeader) &&
                authHeader.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase))
            {
                token = authHeader.Substring("Bearer ".Length).Trim();
            }
            else if (request.Cookies[CookieName] != null)
            {
                token = request.Cookies[CookieName].Value;
            }

            return ValidateToken(token);
        }

        public static int GetUserId(ClaimsPrincipal principal)
        {
            if (principal == null) return 0;
            var claim = principal.FindFirst(ClaimTypes.NameIdentifier);
            int id;
            return claim != null && int.TryParse(claim.Value, out id) ? id : 0;
        }

        public static string GetRole(ClaimsPrincipal principal)
        {
            return principal?.FindFirst(ClaimTypes.Role)?.Value ?? "";
        }

        public static string GetName(ClaimsPrincipal principal)
        {
            return principal?.FindFirst(ClaimTypes.Name)?.Value ?? "";
        }

        public static string GetEmail(ClaimsPrincipal principal)
        {
            return principal?.FindFirst(ClaimTypes.Email)?.Value ?? "";
        }
    }
}