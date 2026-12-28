
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using System.Web.UI;
using MyApplication01.Classes;

namespace MyApplication01.Admin
{
    public partial class SeedCustomers : Page
    {
        private readonly string connectionString =
            ConfigurationManager.ConnectionStrings["Rekcon"].ConnectionString;

        protected void Page_Load(object sender, EventArgs e)
        {
            RoleSecurity.RequireRole(this, "Admin");
        }

        protected void btnGenerate_Click(object sender, EventArgs e)
        {
            List<DemoCustomer> customers =
                new List<DemoCustomer>();

            DataTable customerTable = CreateCustomerTable();

            try
            {
                using (SqlConnection con =
                    new SqlConnection(connectionString))
                {
                    con.Open();

                    // Generate exactly 50 customers.
                    for (int i = 1; i <= 50; i++)
                    {
                        string number = i.ToString("D3");

                        string fullName =
                            "Demo Customer " + number;

                        string password =
                            "Rekon@Cust" + number;

                        // Generate a unique password hash and salt.
                        byte[] passwordHash;
                        byte[] passwordSalt;

                        PasswordHelper.CreatePasswordHash(
                            password,
                            out passwordHash,
                            out passwordSalt
                        );

                        // Find available phone number and email.
                        string phone =
                            GetAvailablePhone(con, i);

                        string email =
                            GetAvailableEmail(con, number);

                        // Add customer details to the TVP DataTable.
                        customerTable.Rows.Add(
                            fullName,
                            phone,
                            email,
                            passwordHash,
                            passwordSalt
                        );

                        // Keep credentials for displaying after insertion.
                        customers.Add(new DemoCustomer
                        {
                            FullName = fullName,
                            PhoneNumber = phone,
                            Email = email,
                            Password = password
                        });
                    }

                    // Send all 50 records to the stored procedure.
                    using (SqlCommand cmd = new SqlCommand(
                        "dbo.sp_GenerateDemoCustomers", con))
                    {
                        cmd.CommandType =
                            CommandType.StoredProcedure;

                        SqlParameter parameter =
                            cmd.Parameters.AddWithValue(
                                "@Customers", customerTable);

                        parameter.SqlDbType =
                            SqlDbType.Structured;

                        parameter.TypeName =
                            "dbo.DemoCustomerSeedType";

                        object result = cmd.ExecuteScalar();

                        int insertedCount =
                            Convert.ToInt32(result);

                        if (insertedCount != 50)
                        {
                            throw new Exception(
                                "Expected 50 inserted customers.");
                        }
                    }
                }

                // Show credentials after successful insertion.
                gvCustomers.DataSource = customers;
                gvCustomers.DataBind();

                lblMessage.Text =
                    "Successfully inserted 50 customers into REKONDB.";

                lblMessage.ForeColor =
                    System.Drawing.Color.Green;
            }
            catch (Exception ex)
            {
                gvCustomers.DataSource = null;
                gvCustomers.DataBind();

                lblMessage.Text =
                    "Error: " + Server.HtmlEncode(ex.Message);

                lblMessage.ForeColor =
                    System.Drawing.Color.Red;
            }
        }

        private DataTable CreateCustomerTable()
        {
            DataTable table = new DataTable();

            table.Columns.Add(
                "FullName", typeof(string));

            table.Columns.Add(
                "PhoneNumber", typeof(string));

            table.Columns.Add(
                "Email", typeof(string));

            table.Columns.Add(
                "PasswordHash", typeof(byte[]));

            table.Columns.Add(
                "PasswordSalt", typeof(byte[]));

            return table;
        }

        private string GetAvailablePhone(
            SqlConnection con, int customerNumber)
        {
            long candidate =
                9000000000L + customerNumber;

            while (candidate <= 9999999999L)
            {
                string phone = candidate.ToString();

                using (SqlCommand cmd = new SqlCommand(
                    @"SELECT COUNT(1)
                      FROM dbo.Users
                      WHERE PhoneNumber = @PhoneNumber;",
                    con))
                {
                    cmd.Parameters.Add(
                        "@PhoneNumber",
                        SqlDbType.NVarChar,
                        20
                    ).Value = phone;

                    int count =
                        Convert.ToInt32(cmd.ExecuteScalar());

                    if (count == 0)
                        return phone;
                }

                candidate++;
            }

            throw new Exception(
                "No available phone number was found.");
        }

        private string GetAvailableEmail(
            SqlConnection con, string number)
        {
            string email =
                "demo.customer" + number + "@rekon.test";

            int suffix = 1;

            while (true)
            {
                using (SqlCommand cmd = new SqlCommand(
                    @"SELECT COUNT(1)
                      FROM dbo.Users
                      WHERE Email = @Email;",
                    con))
                {
                    cmd.Parameters.Add(
                        "@Email",
                        SqlDbType.NVarChar,
                        150
                    ).Value = email;

                    int count =
                        Convert.ToInt32(cmd.ExecuteScalar());

                    if (count == 0)
                        return email;
                }

                email =
                    "demo.customer" + number +
                    "." + suffix + "@rekon.test";

                suffix++;
            }
        }

        public class DemoCustomer
        {
            public string FullName { get; set; }

            public string PhoneNumber { get; set; }

            public string Email { get; set; }

            public string Password { get; set; }
        }
    }
}
