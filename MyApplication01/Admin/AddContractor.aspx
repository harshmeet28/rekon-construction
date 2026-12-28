<%@ Page Title="Add Contractor" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="AddContractor.aspx.cs" Inherits="MyApplication01.Admin.AddContractor" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .ac-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16px; }
        .ac-full { grid-column: 1 / -1; }
        .ac-label { display: block; font-size: 12.5px; font-weight: 700; color: #334155; margin-bottom: 6px; }
        .ac-req { color: #dc2626; margin-left: 2px; }
        .ac-input, .ac-select, .ac-textarea {
            width: 100%;
            height: 40px;
            padding: 0 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13.5px;
            color: var(--rk-text);
            background: #fff;
            outline: none;
            font-family: inherit;
        }
        .ac-textarea { height: 84px; padding: 10px 12px; resize: vertical; }
        .ac-input:focus, .ac-select:focus, .ac-textarea:focus { border-color: var(--rk-emerald); box-shadow: 0 0 0 2px rgba(16, 185, 149, 0.14); }
        .ac-input.input-error, .ac-select.input-error { border-color: #dc2626; background: #fef2f2; }
        .ac-err { display: block; color: #dc2626; font-size: 11.5px; font-weight: 600; margin-top: 4px; }

        .ac-status { display: none; padding: 12px 14px; border-radius: 9px; font-size: 13px; font-weight: 600; margin-bottom: 16px; }
        .ac-status.ok { display: block; background: #ecfdf5; border: 1px solid #a7f3d0; color: #065f46; }
        .ac-status.err { display: block; background: #fef2f2; border: 1px solid #fecaca; color: #991b1b; }

        .ac-upload-card {
            border: 1.5px dashed #b9d4cc;
            border-radius: 12px;
            padding: 16px;
            background: #f8fbfa;
            display: flex;
            align-items: center;
            gap: 14px;
            flex-wrap: wrap;
        }
        .ac-preview {
            width: 68px;
            height: 68px;
            border-radius: 10px;
            background: #dff5ed;
            color: #075b55;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 12px;
            font-weight: 800;
            overflow: hidden;
            flex-shrink: 0;
        }
        .ac-preview img { width: 100%; height: 100%; object-fit: cover; display: block; }
        .ac-upload-info { flex: 1; min-width: 180px; }
        .ac-upload-info strong { display: block; font-size: 13px; color: var(--rk-side-bg); margin-bottom: 3px; }
        .ac-upload-info small { display: block; font-size: 11.5px; color: var(--rk-muted); margin-bottom: 8px; }
        .ac-upload-actions { display: flex; gap: 8px; align-items: center; flex-wrap: wrap; }
        .ac-file-input { display: none; }
        .ac-upload-msg { font-size: 11.5px; font-weight: 600; margin-top: 6px; color: var(--rk-primary); }
        .ac-upload-msg.err { color: #b91c1c; }

        .ac-foot {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 22px;
            padding-top: 18px;
            border-top: 1px solid var(--rk-border);
        }
        @media (max-width: 720px) { .ac-grid { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <section class="rk-hero">
        <div class="rk-hero-inner">
            <div class="rk-kicker"><span class="rk-kicker-dot"></span> Operations &bull; Partner Onboarding</div>
            <h1 id="acPageHeading">Add New Contractor / Vendor</h1>
            <p>Save partner details, GSTIN/PAN tax info, logo, and trade license documents using instant AJAX uploads.</p>
            <div class="rk-hero-actions">
                <a class="rk-hero-btn" href="<%= ResolveUrl("~/Admin/ContractorsList.aspx") %>">&larr; Back to Directory</a>
            </div>
        </div>
    </section>

    <section class="rk-panel">
        <div id="acStatus" class="ac-status"></div>

        <input type="hidden" id="hfContractorId" value="0" />
        <input type="hidden" id="hfLogoPath" value="" />
        <input type="hidden" id="hfLicenseDocPath" value="" />

        <div class="ac-grid">
            <div>
                <label class="ac-label" for="txtCompanyName">Company / Firm Name<span class="ac-req">*</span></label>
                <input type="text" id="txtCompanyName" class="ac-input" maxlength="150" placeholder="e.g., Shivalik Civil Works Pvt. Ltd." />
            </div>

            <div>
                <label class="ac-label" for="txtContactPerson">Primary Contact Person<span class="ac-req">*</span></label>
                <input type="text" id="txtContactPerson" class="ac-input" maxlength="120" placeholder="e.g., Rajesh Verma" />
            </div>

            <div>
                <label class="ac-label" for="ddlCategory">Trade Category<span class="ac-req">*</span></label>
                <select id="ddlCategory" class="ac-select">
                    <option value="">-- Select Category --</option>
                    <option value="Civil Construction">Civil Construction</option>
                    <option value="Electrical">Electrical</option>
                    <option value="Plumbing &amp; Sanitary">Plumbing &amp; Sanitary</option>
                    <option value="Interior &amp; Finishing">Interior &amp; Finishing</option>
                    <option value="Structural Engineering">Structural Engineering</option>
                    <option value="HVAC">HVAC</option>
                    <option value="Architecture">Architecture</option>
                    <option value="Material Supplier">Material Supplier</option>
                    <option value="Other">Other</option>
                </select>
            </div>

            <div>
                <label class="ac-label" for="txtPhone">Phone Number<span class="ac-req">*</span></label>
                <input type="tel" id="txtPhone" class="ac-input" maxlength="20" placeholder="+919876543210" />
            </div>

            <div>
                <label class="ac-label" for="txtEmail">Business Email<span class="ac-req">*</span></label>
                <input type="email" id="txtEmail" class="ac-input" maxlength="150" placeholder="billing@company.in" />
            </div>

            <div>
                <label class="ac-label" for="txtRating">Vendor Rating (0.0 – 5.0)</label>
                <input type="number" id="txtRating" class="ac-input" min="0" max="5" step="0.1" value="4.0" />
            </div>

            <div>
                <label class="ac-label" for="txtGstin">GSTIN (Optional)</label>
                <input type="text" id="txtGstin" class="ac-input" maxlength="15" placeholder="03ABCDE1234F1Z5" style="text-transform:uppercase;" />
            </div>

            <div>
                <label class="ac-label" for="txtPan">PAN Number (Optional)</label>
                <input type="text" id="txtPan" class="ac-input" maxlength="10" placeholder="ABCDE1234F" style="text-transform:uppercase;" />
            </div>

            <div>
                <label class="ac-label" for="txtCity">City<span class="ac-req">*</span></label>
                <input type="text" id="txtCity" class="ac-input" maxlength="80" placeholder="e.g., Mohali" />
            </div>

            <div>
                <label class="ac-label" for="txtState">State<span class="ac-req">*</span></label>
                <input type="text" id="txtState" class="ac-input" maxlength="80" placeholder="e.g., Punjab" />
            </div>

            <div class="ac-full">
                <label class="ac-label" for="txtAddress">Registered Address (Optional)</label>
                <input type="text" id="txtAddress" class="ac-input" maxlength="300" placeholder="Plot / Sector / Street address" />
            </div>

            <!-- LOGO UPLOAD (AJAX -> UploadImage.ashx) -->
            <div>
                <label class="ac-label">Company Logo (JPG, PNG, WebP — max 5 MB)</label>
                <div class="ac-upload-card">
                    <div class="ac-preview" id="logoPreview">LOGO</div>
                    <div class="ac-upload-info">
                        <strong>Upload Brand Logo</strong>
                        <small>Uploads instantly via UploadImage.ashx</small>
                        <div class="ac-upload-actions">
                            <input type="file" id="fileLogo" class="ac-file-input" accept=".jpg,.jpeg,.png,.webp" />
                            <button type="button" id="btnPickLogo" class="rk-portal-btn-outline" style="height:34px;font-size:12.5px;">Choose Image</button>
                            <button type="button" id="btnClearLogo" class="rk-portal-btn-outline" style="height:34px;font-size:12.5px;display:none;">Remove</button>
                        </div>
                        <div id="logoUploadMsg" class="ac-upload-msg"></div>
                    </div>
                </div>
            </div>

            <!-- LICENSE DOC UPLOAD (AJAX -> UploadImage.ashx) -->
            <div>
                <label class="ac-label">License / Registration Proof (PDF or Image — max 5 MB)</label>
                <div class="ac-upload-card">
                    <div class="ac-preview" id="docPreview">PDF</div>
                    <div class="ac-upload-info">
                        <strong>Upload Trade License</strong>
                        <small>Accepted: PDF, JPG, PNG, WebP</small>
                        <div class="ac-upload-actions">
                            <input type="file" id="fileLicense" class="ac-file-input" accept=".pdf,.jpg,.jpeg,.png,.webp" />
                            <button type="button" id="btnPickDoc" class="rk-portal-btn-outline" style="height:34px;font-size:12.5px;">Choose File</button>
                            <a id="lnkViewDoc" href="#" target="_blank" rel="noopener" class="rk-portal-btn-outline" style="height:34px;font-size:12.5px;display:none;">View File</a>
                            <button type="button" id="btnClearDoc" class="rk-portal-btn-outline" style="height:34px;font-size:12.5px;display:none;">Remove</button>
                        </div>
                        <div id="docUploadMsg" class="ac-upload-msg"></div>
                    </div>
                </div>
            </div>

            <div>
                <label class="ac-label" for="ddlActive">Account Status</label>
                <select id="ddlActive" class="ac-select">
                    <option value="1" selected="selected">Active</option>
                    <option value="0">Inactive</option>
                </select>
            </div>

            <div class="ac-full">
                <label class="ac-label" for="txtNotes">Internal Notes (Optional)</label>
                <textarea id="txtNotes" class="ac-textarea" maxlength="500" placeholder="Key strengths, typical project scale, payment terms..."></textarea>
            </div>
        </div>

        <div class="ac-foot">
            <a class="rk-portal-btn-outline" href="<%= ResolveUrl("~/Admin/ContractorsList.aspx") %>">Cancel</a>
            <button type="button" id="btnSaveContractor" class="rk-portal-btn">Save Contractor</button>
        </div>
    </section>

    <script type="text/javascript">
        $(document).ready(function () {
            var editId = parseInt("<%= EditContractorId %>", 10) || 0;
            var getUrl = "<%= ResolveUrl("~/Admin/AddContractor.aspx/GetContractorById") %>";
            var saveUrl = "<%= ResolveUrl("~/Admin/AddContractor.aspx/SaveContractor") %>";
            var uploadUrl = "<%= ResolveUrl("~/Handlers/UploadImage.ashx") %>";
            var listUrl = "<%= ResolveUrl("~/Admin/ContractorsList.aspx") %>";

            var fieldMap = {
                CompanyName: "#txtCompanyName",
                ContactPerson: "#txtContactPerson",
                Category: "#ddlCategory",
                Phone: "#txtPhone",
                Email: "#txtEmail",
                GSTIN: "#txtGstin",
                PANNumber: "#txtPan",
                City: "#txtCity",
                State: "#txtState",
                Rating: "#txtRating"
            };

            function showStatus(msg, isError) {
                $("#acStatus").attr("class", "ac-status " + (isError ? "err" : "ok")).text(msg);
                window.scrollTo({ top: 0, behavior: "smooth" });
            }

            function clearErrors() {
                $(".input-error").removeClass("input-error");
                $(".ac-err").remove();
                $("#acStatus").attr("class", "ac-status").text("");
            }

            function showFieldError(selector, msg) {
                var $el = $(selector);
                if (!$el.length) return;
                $el.addClass("input-error");
                $el.parent().append($("<span class='ac-err'></span>").text(msg));
            }

            function setLogoState(fileUrl) {
                $("#hfLogoPath").val(fileUrl || "");
                var $preview = $("#logoPreview").empty();
                if (fileUrl) {
                    $preview.append($("<img>").attr("src", fileUrl).attr("alt", "Logo"));
                    $("#btnClearLogo").show();
                } else {
                    $preview.text("LOGO");
                    $("#btnClearLogo").hide();
                }
            }

            function setDocState(fileUrl) {
                $("#hfLicenseDocPath").val(fileUrl || "");
                if (fileUrl) {
                    $("#docPreview").text(fileUrl.toLowerCase().indexOf(".pdf") > -1 ? "PDF OK" : "IMG OK");
                    $("#lnkViewDoc").attr("href", fileUrl).show();
                    $("#btnClearDoc").show();
                } else {
                    $("#docPreview").text("PDF");
                    $("#lnkViewDoc").attr("href", "#").hide();
                    $("#btnClearDoc").hide();
                }
            }

            function uploadFile(fileInput, msgSelector, onSuccess) {
                var file = fileInput.files && fileInput.files[0];
                if (!file) return;

                var $msg = $(msgSelector).removeClass("err").text("Uploading...");
                var fd = new FormData();
                fd.append("folder", "contractors");
                fd.append("file", file);

                $.ajax({
                    type: "POST",
                    url: uploadUrl,
                    data: fd,
                    processData: false,
                    contentType: false,
                    skipLoader: true,
                    success: function(res) {
                        if (res && res.Success) {
                            $msg.removeClass("err").text("Uploaded: " + (res.OriginalName || res.FileName));
                            onSuccess(res.FileUrl);
                        } else {
                            $msg.addClass("err").text((res && res.Message) || "Upload failed.");
                        }
                    },
                    error: function(xhr) {
                        var errText = "Upload failed (HTTP " + xhr.status + ").";
                        if (xhr.responseJSON && xhr.responseJSON.Message) {
                            errText = xhr.responseJSON.Message;
                        }
                        $msg.addClass("err").text(errText);
                    },
                    complete: function() {
                        fileInput.value = "";
                    }
                });
            }

            // Load existing record in Edit mode
            if (editId > 0) {
                $("#hfContractorId").val(editId);
                $("#acPageHeading").text("Edit Contractor #" + editId);
                $("#btnSaveContractor").text("Update Contractor");

                $.ajax({
                    type: "POST",
                    url: getUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ contractorId: editId }),
                    success: function(res) {
                        var d = res && res.d;
                        if (!d || !d.Success || !d.Item) {
                            showStatus((d && d.Message) || "Contractor not found.", true);
                            $("#btnSaveContractor").prop("disabled", true);
                            return;
                        }
                        var c = d.Item;
                        $("#txtCompanyName").val(c.CompanyName);
                        $("#txtContactPerson").val(c.ContactPerson);
                        $("#ddlCategory").val(c.Category);
                        $("#txtPhone").val(c.Phone);
                        $("#txtEmail").val(c.Email);
                        $("#txtGstin").val(c.GSTIN);
                        $("#txtPan").val(c.PANNumber);
                        $("#txtCity").val(c.City);
                        $("#txtState").val(c.State);
                        $("#txtAddress").val(c.Address);
                        $("#txtRating").val(Number(c.Rating || 0).toFixed(1));
                        $("#ddlActive").val(c.IsActive ? "1" : "0");
                        $("#txtNotes").val(c.Notes);
                        setLogoState(c.LogoPath);
                        setDocState(c.LicenseDocPath);
                    },
                    error: function(xhr) {
                        showStatus("HTTP " + xhr.status + ": Failed to load contractor details.", true);
                    }
                });
            }

            // Uppercase tax IDs automatically
            $("#txtGstin, #txtPan").on("input", function() {
                this.value = this.value.toUpperCase().replace(/[^A-Z0-9]/g, "");
            });

            // Upload triggers
            $("#btnPickLogo").on("click", function() { $("#fileLogo").click(); });
            $("#fileLogo").on("change", function() {
                uploadFile(this, "#logoUploadMsg", setLogoState);
            });
            $("#btnClearLogo").on("click", function() {
                setLogoState("");
                $("#logoUploadMsg").removeClass("err").text("");
            });

            $("#btnPickDoc").on("click", function() { $("#fileLicense").click(); });
            $("#fileLicense").on("change", function() {
                uploadFile(this, "#docUploadMsg", setDocState);
            });
            $("#btnClearDoc").on("click", function() {
                setDocState("");
                $("#docUploadMsg").removeClass("err").text("");
            });

            // Clear inline field error on edit
            $(".ac-input, .ac-select").on("input change", function() {
                $(this).removeClass("input-error").parent().find(".ac-err").remove();
            });

            // Save contractor
            $("#btnSaveContractor").on("click", function() {
                clearErrors();
                var $btn = $(this);

                var payload = {
                    ContractorId: parseInt($("#hfContractorId").val(), 10) || 0,
                    CompanyName: $.trim($("#txtCompanyName").val()),
                    ContactPerson: $.trim($("#txtContactPerson").val()),
                    Category: $("#ddlCategory").val(),
                    Phone: $.trim($("#txtPhone").val()),
                    Email: $.trim($("#txtEmail").val()),
                    GSTIN: $.trim($("#txtGstin").val()).toUpperCase(),
                    PANNumber: $.trim($("#txtPan").val()).toUpperCase(),
                    City: $.trim($("#txtCity").val()),
                    State: $.trim($("#txtState").val()),
                    Address: $.trim($("#txtAddress").val()),
                    Rating: parseFloat($("#txtRating").val()) || 0,
                    LogoPath: $("#hfLogoPath").val(),
                    LicenseDocPath: $("#hfLicenseDocPath").val(),
                    Notes: $.trim($("#txtNotes").val()),
                    IsActive: $("#ddlActive").val() === "1"
                };

                $btn.prop("disabled", true).text("Saving...");

                $.ajax({
                    type: "POST",
                    url: saveUrl,
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ req: payload }),
                    success: function(res) {
                        var r = res && res.d;
                        if (!r) {
                            showStatus("Unexpected server response.", true);
                            return;
                        }
                        if (!r.Success) {
                            showStatus(r.Message || "Please fix validation errors.", true);
                            if (r.FieldErrors) {
                                $.each(r.FieldErrors, function(key, msg) {
                                    if (fieldMap[key]) showFieldError(fieldMap[key], msg);
                                });
                            }
                            return;
                        }

                        if (typeof AlertConfirmWithoutReload === "function") {
                            AlertConfirmWithoutReload(r.Message, listUrl);
                        } else {
                            window.location.href = listUrl;
                        }
                    },
                    error: function(xhr) {
                        showStatus("HTTP " + xhr.status + ": Failed to save contractor.", true);
                    },
                    complete: function() {
                        $btn.prop("disabled", false).text(editId > 0 ? "Update Contractor" : "Save Contractor");
                    }
                });
            });
        });
    </script>
</asp:Content>