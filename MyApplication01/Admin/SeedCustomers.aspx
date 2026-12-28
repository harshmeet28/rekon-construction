
<%@ Page Language="C#" AutoEventWireup="true"
    CodeBehind="SeedCustomers.aspx.cs"
    Inherits="MyApplication01.Admin.SeedCustomers" %>

<!DOCTYPE html>
<html>
<head runat="server">
    <title>Generate Demo Customers</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background: #f4f6f9;
            padding: 35px;
        }

        .container {
            max-width: 1050px;
            margin: auto;
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 3px 15px rgba(0,0,0,.08);
        }

        h2 { margin-top: 0; color: #263238; }

        .description {
            color: #666;
            line-height: 1.6;
        }

        .generate-btn {
            background: #1677d2;
            color: white;
            border: none;
            padding: 13px 22px;
            border-radius: 5px;
            cursor: pointer;
            font-size: 15px;
            margin: 15px 0;
        }

        .generate-btn:hover { background: #105fa9; }

        .message {
            display: block;
            margin: 15px 0;
            font-weight: bold;
        }

        .table-wrapper { overflow-x: auto; }

        .customer-table {
            width: 100%;
            border-collapse: collapse;
            margin-top: 20px;
        }

        .customer-table th,
        .customer-table td {
            padding: 12px;
            border: 1px solid #e5e7eb;
            text-align: left;
            font-size: 13px;
        }

        .customer-table th {
            background: #f1f4f8;
        }

        .warning {
            background: #fff8e5;
            padding: 12px;
            border-left: 4px solid #e5a000;
            margin-top: 20px;
            color: #765500;
        }
    </style>
</head>

<body>
<form id="form1" runat="server">

    <div class="container">

        <h2>Demo Customer Generator</h2>

        <p class="description">
            Generate 50 sample customer accounts for the REKON
            Construction website.
        </p>

        <p>
            <strong>Number of customers:</strong> 50
        </p>

        <asp:Button
            ID="btnGenerate"
            runat="server"
            Text="Generate 50 Customers"
            CssClass="generate-btn"
            OnClientClick="return confirm('Are you sure you want to insert 50 demo customers?');"
            OnClick="btnGenerate_Click" />

        <asp:Label
            ID="lblMessage"
            runat="server"
            CssClass="message" />

        <div class="table-wrapper">

            <asp:GridView
                ID="gvCustomers"
                runat="server"
                AutoGenerateColumns="False"
                CssClass="customer-table"
                EmptyDataText="No customers generated yet.">

                <Columns>

                    <asp:BoundField
                        DataField="FullName"
                        HeaderText="Customer Name" />

                    <asp:BoundField
                        DataField="PhoneNumber"
                        HeaderText="Phone Number" />

                    <asp:BoundField
                        DataField="Email"
                        HeaderText="Email" />

                    <asp:BoundField
                        DataField="Password"
                        HeaderText="Initial Password" />

                </Columns>

            </asp:GridView>

        </div>

        <div class="warning">
            Save the generated credentials before deleting this page.
            Passwords are not stored as plaintext in the database.
        </div>

    </div>

</form>
</body>
</html>
