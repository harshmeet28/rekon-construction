using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Security.Claims;
using System.Web.Http;
using MyApplication01.Classes;

namespace MyApplication01.Controllers
{
    [RoutePrefix("api/projects")]
    public class ProjectsController : ApiController
    {
        private readonly string connectionString =
            ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString;

        // GET /api/projects — Any authenticated user (Admin, Employee, Agent, Customer)
        [HttpGet]
        [Route("")]
        [JwtAuthorize]
        public IHttpActionResult GetAll(int? categoryId = null, string search = null)
        {
            List<ProjectApiDto> list = new List<ProjectApiDto>();

            using (SqlConnection con = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetArchitectureProjects", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@CategoryId", SqlDbType.Int).Value = (object)categoryId ?? DBNull.Value;
                cmd.Parameters.Add("@SearchTerm", SqlDbType.NVarChar, 120).Value =
                    string.IsNullOrWhiteSpace(search) ? (object)DBNull.Value : search.Trim();

                con.Open();
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        list.Add(new ProjectApiDto
                        {
                            ProjectId = Convert.ToInt32(r["ProjectId"]),
                            CategoryId = Convert.ToInt32(r["CategoryId"]),
                            CategoryName = Convert.ToString(r["CategoryName"]),
                            Title = Convert.ToString(r["Title"]),
                            Description = Convert.ToString(r["Description"]),
                            ImageUrl = Convert.ToString(r["ImageUrl"]),
                            AreaSpec = Convert.ToString(r["AreaSpec"]),
                            EstimatedDurationMonths = Convert.ToInt32(r["EstimatedDurationMonths"]),
                            EstimatedConstructionCostINR = Convert.ToDecimal(r["EstimatedConstructionCostINR"]),
                            BookingFeeINR = Convert.ToDecimal(r["BookingFeeINR"]),
                            CancellationDeductionPct = Convert.ToDecimal(r["CancellationDeductionPct"]),
                            LocationScope = Convert.ToString(r["LocationScope"])
                        });
                    }
                }
            }

            return Ok(new { success = true, count = list.Count, projects = list });
        }

        // POST /api/projects — ONLY Admin & Employee
        [HttpPost]
        [Route("")]
        [JwtAuthorize("Admin", "Employee")]
        public IHttpActionResult Create([FromBody] ProjectApiDto model)
        {
            if (model == null || string.IsNullOrWhiteSpace(model.Title) || model.CategoryId <= 0)
                return BadRequest("CategoryId and Title are required.");

            // Verified UserId extracted securely from the signed JWT
            int currentUserId = JwtTokenService.GetUserId(User as ClaimsPrincipal);

            string imgUrl = string.IsNullOrWhiteSpace(model.ImageUrl)
                ? "https://images.unsplash.com/photo-1503387762-592deb58ef4e?auto=format&fit=crop&w=900&q=80"
                : model.ImageUrl.Trim();

            int newId;
            using (SqlConnection con = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_InsertArchitectureProject", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@CategoryId", SqlDbType.Int).Value = model.CategoryId;
                cmd.Parameters.Add("@Title", SqlDbType.NVarChar, 180).Value = model.Title.Trim();
                cmd.Parameters.Add("@Description", SqlDbType.NVarChar).Value = model.Description ?? "";
                cmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 400).Value = imgUrl;
                cmd.Parameters.Add("@AreaSpec", SqlDbType.NVarChar, 80).Value = model.AreaSpec ?? "2,500 sq.ft";
                cmd.Parameters.Add("@EstimatedDurationMonths", SqlDbType.Int).Value =
                    model.EstimatedDurationMonths > 0 ? model.EstimatedDurationMonths : 12;
                cmd.Parameters.Add("@EstimatedConstructionCostINR", SqlDbType.Decimal).Value = model.EstimatedConstructionCostINR;
                cmd.Parameters.Add("@BookingFeeINR", SqlDbType.Decimal).Value = model.BookingFeeINR;
                cmd.Parameters.Add("@CancellationDeductionPct", SqlDbType.Decimal).Value =
                    model.CancellationDeductionPct >= 20 && model.CancellationDeductionPct <= 30 ? model.CancellationDeductionPct : 25;
                cmd.Parameters.Add("@LocationScope", SqlDbType.NVarChar, 120).Value = model.LocationScope ?? "Pan India";
                cmd.Parameters.Add("@CreatedByUserId", SqlDbType.Int).Value = currentUserId > 0 ? (object)currentUserId : DBNull.Value;

                con.Open();
                newId = Convert.ToInt32(cmd.ExecuteScalar());
            }

            model.ProjectId = newId;
            model.ImageUrl = imgUrl;
            return Created($"/api/projects/{newId}", new { success = true, project = model });
        }

        // PUT /api/projects/{id} — ONLY Admin & Employee
        [HttpPut]
        [Route("{id:int}")]
        [JwtAuthorize("Admin", "Employee")]
        public IHttpActionResult Update(int id, [FromBody] ProjectApiDto model)
        {
            if (model == null || string.IsNullOrWhiteSpace(model.Title))
                return BadRequest("Valid project details are required.");

            int rows;
            using (SqlConnection con = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_UpdateArchitectureProject", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value = id;
                cmd.Parameters.Add("@CategoryId", SqlDbType.Int).Value = model.CategoryId;
                cmd.Parameters.Add("@Title", SqlDbType.NVarChar, 180).Value = model.Title.Trim();
                cmd.Parameters.Add("@Description", SqlDbType.NVarChar).Value = model.Description ?? "";
                cmd.Parameters.Add("@ImageUrl", SqlDbType.NVarChar, 400).Value = model.ImageUrl ?? "";
                cmd.Parameters.Add("@AreaSpec", SqlDbType.NVarChar, 80).Value = model.AreaSpec ?? "2,500 sq.ft";
                cmd.Parameters.Add("@EstimatedDurationMonths", SqlDbType.Int).Value = model.EstimatedDurationMonths > 0 ? model.EstimatedDurationMonths : 12;
                cmd.Parameters.Add("@EstimatedConstructionCostINR", SqlDbType.Decimal).Value = model.EstimatedConstructionCostINR;
                cmd.Parameters.Add("@BookingFeeINR", SqlDbType.Decimal).Value = model.BookingFeeINR;
                cmd.Parameters.Add("@CancellationDeductionPct", SqlDbType.Decimal).Value =
                    model.CancellationDeductionPct >= 20 && model.CancellationDeductionPct <= 30 ? model.CancellationDeductionPct : 25;
                cmd.Parameters.Add("@LocationScope", SqlDbType.NVarChar, 120).Value = model.LocationScope ?? "Pan India";

                con.Open();
                rows = Convert.ToInt32(cmd.ExecuteScalar());
            }

            if (rows == 0) return NotFound();
            return Ok(new { success = true, message = "Project updated." });
        }

        // DELETE /api/projects/{id} — ONLY Admin & Employee
        [HttpDelete]
        [Route("{id:int}")]
        [JwtAuthorize("Admin", "Employee")]
        public IHttpActionResult Delete(int id)
        {
            int rows;
            using (SqlConnection con = new SqlConnection(connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_ArchiveArchitectureProject", con))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@ProjectId", SqlDbType.Int).Value = id;
                con.Open();
                rows = Convert.ToInt32(cmd.ExecuteScalar());
            }

            if (rows == 0) return NotFound();
            return Ok(new { success = true, message = "Project archived." });
        }
    }
}