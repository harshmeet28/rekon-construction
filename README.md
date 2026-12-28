# REKON Construction — Multi-Role Web Platform

A full-stack construction services, architecture blueprint booking, and multi-role management platform built with **ASP.NET WebForms (.NET Framework 4.6.2)**, **C#**, **ADO.NET**, and **SQL Server (`REKONDB`)** using a 4-tier architecture:

```text
Presentation (.aspx / CSS / jQuery)
  → Code-Behind & [WebMethod] Endpoints (.aspx.cs)
    → Repository / Business Logic (MyApplication01.Classes/Repository)
      → Data Access & Stored Procedures (MyApplication01.Classes/Classes → REKONDB)
