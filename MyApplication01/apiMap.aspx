<%@ Page Title="Users & Map API" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="apiMap.aspx.cs" Inherits="MyApplication01.apiMap" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .map-card {
            background: #fff;
            border: 1px solid #dbe7e3;
            border-radius: 14px;
            padding: 24px;
            margin-bottom: 22px;
            box-shadow: 0 6px 20px rgba(3, 47, 53, .05);
        }
        .map-card h2 {
            margin: 0 0 6px;
            color: #032f35;
            font-size: 21px;
        }
        .map-sub {
            margin: 0 0 18px;
            color: #5b7672;
            font-size: 13.5px;
        }
        .map-controls {
            display: grid;
            grid-template-columns: 1.8fr 130px auto;
            gap: 14px;
            align-items: end;
        }
        .map-field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #183b3a;
            margin-bottom: 6px;
        }
        .map-input {
            width: 100%;
            height: 42px;
            padding: 0 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13.5px;
            outline: none;
        }
        .map-input:focus {
            border-color: #10b995;
            box-shadow: 0 0 0 3px rgba(16, 185, 149, .14);
        }
        .map-btn {
            height: 42px;
            padding: 0 22px;
            border: none;
            border-radius: 8px;
            background: #075b55;
            color: #fff;
            font-size: 13.5px;
            font-weight: 700;
            cursor: pointer;
            transition: background .2s ease;
            white-space: nowrap;
        }
        .map-btn:hover { background: #10b995; }
        .map-btn:disabled { background: #94a3b8; cursor: not-allowed; }
        .map-btn-secondary {
            background: #e2ece9;
            color: #183b3a;
        }
        .map-btn-secondary:hover { background: #cbd9d5; }

        .map-status {
            margin-top: 12px;
            font-size: 13px;
            font-weight: 700;
            min-height: 18px;
        }
        .map-status.ok { color: #057a55; }
        .map-status.err { color: #b91c1c; }

        /* GOOGLE MAP PANEL */
        .map-meta-bar {
            display: flex;
            flex-wrap: wrap;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            padding: 12px 16px;
            border-radius: 10px;
            background: #f0fdfa;
            border: 1px solid #ccfbf1;
            margin-bottom: 14px;
            font-size: 13px;
            color: #032f35;
        }
        .map-coord-pill {
            background: #032f35;
            color: #6ee7b7;
            padding: 5px 12px;
            border-radius: 999px;
            font-family: Consolas, monospace;
            font-size: 12px;
            font-weight: 700;
        }
        .map-frame-wrap {
            width: 100%;
            height: 380px;
            border-radius: 12px;
            overflow: hidden;
            border: 1px solid #cbd9d5;
            background: #eef4f2;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .map-frame {
            width: 100%;
            height: 100%;
            border: 0;
        }

        /* TABLE */
        .map-table-wrap { overflow-x: auto; margin-top: 12px; }
        .map-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        .map-table th, .map-table td {
            text-align: left;
            padding: 11px 10px;
            border-bottom: 1px solid #e2ece9;
            vertical-align: middle;
        }
        .map-table th {
            background: #032f35;
            color: #e8fff7;
            font-weight: 700;
            white-space: nowrap;
        }
        .map-table tr:hover td { background: #f3f9f7; }
        .map-table tr.row-selected td { background: #ecfdf5; }

        .row-actions {
            display: flex;
            align-items: center;
            gap: 6px;
            white-space: nowrap;
        }
        .btn-pin {
            padding: 6px 10px;
            border: 1px solid #0284c7;
            border-radius: 6px;
            background: #f0f9ff;
            color: #0369a1;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
        }
        .btn-pin:hover { background: #0284c7; color: #fff; }

        .btn-update {
            padding: 6px 10px;
            border: 1px solid #0b655b;
            border-radius: 6px;
            background: #ecfdf5;
            color: #065f46;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
        }
        .btn-update:hover { background: #0b655b; color: #fff; }

        .btn-delete {
            width: 29px;
            height: 29px;
            border: 1px solid #fca5a5;
            border-radius: 6px;
            background: #fef2f2;
            color: #b91c1c;
            font-size: 16px;
            font-weight: 800;
            line-height: 1;
            cursor: pointer;
        }
        .btn-delete:hover { background: #dc2626; border-color: #dc2626; color: #fff; }

        /* EDIT MODAL */
        .modal-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(3, 47, 53, .55);
            z-index: 9999;
            align-items: center;
            justify-content: center;
            padding: 18px;
        }
        .modal-backdrop.open { display: flex; }
        .modal-box {
            width: 100%;
            max-width: 560px;
            background: #fff;
            border-radius: 14px;
            padding: 26px;
            box-shadow: 0 24px 48px rgba(0, 0, 0, .24);
        }
        .modal-box h3 {
            margin: 0 0 18px;
            color: #032f35;
            font-size: 20px;
        }
        .modal-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
        }
        .modal-grid .full { grid-column: 1 / -1; }
        .modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 20px;
        }

        @media (max-width: 820px) {
            .map-controls,
            .modal-grid { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <!-- FETCH BAR -->
    <div class="map-card">
        <h2>
            Users &amp; Google Map Explorer
            <span id="dataSourceBadge" class="source-badge live" style="display:none;"></span>
        </h2>        
        <p class="map-sub">
            Fetches users from <code>dummyjson.com/users</code> via C# backend, sends selected coordinates
            to Google Maps, and supports live <strong>PUT</strong> (Update) and <strong>DELETE</strong> actions.
        </p>

        <div class="map-controls">
            <div class="map-field">
                <label for="txtSearchUser">Search Name (optional)</label>
                <input type="text" id="txtSearchUser" class="map-input" placeholder="e.g., Emily, Michael, Sophia" />
            </div>

            <div class="map-field">
                <label for="txtUserLimit">Max Users</label>
                <input type="number" id="txtUserLimit" class="map-input" value="15" min="1" max="50" />
            </div>

            <button type="button" id="btnFetchUsers" class="map-btn">Fetch Users</button>
        </div>

        <div id="fetchStatus" class="map-status"></div>
    </div>

    <!-- GOOGLE MAP SECTION -->
    <div class="map-card">
        <h2>User Location on Google Maps</h2>
        <div class="map-meta-bar">
            <span id="mapSelectedLabel"><strong>Selected:</strong> Click "Map" on any user row below</span>
            <span id="mapCoordBadge" class="map-coord-pill">Lat: -- | Lng: --</span>
        </div>

        <div class="map-frame-wrap">
            <iframe
                id="googleMapFrame"
                class="map-frame"
                loading="lazy"
                referrerpolicy="no-referrer-when-downgrade"
                src="about:blank">
            </iframe>
        </div>
        <div id="mapStatus" class="map-status"></div>
    </div>

    <!-- USERS TABLE -->
    <div class="map-card">
        <h2>Users Directory</h2>
        <div id="tableStatus" class="map-status" style="margin-top:0;margin-bottom:10px;"></div>

        <div class="map-table-wrap">
            <table class="map-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>First Name</th>
                        <th>Last Name</th>
                        <th>Age</th>
                        <th>Gender</th>
                        <th>City</th>
                        <th>Company Name</th>
                        <th>Title</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody id="usersTableBody">
                    <tr>
                        <td colspan="9" style="color:#64748b;">Loading users...</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <!-- UPDATE MODAL -->
    <div id="userEditBackdrop" class="modal-backdrop">
        <div class="modal-box">
            <h3>Update User #<span id="editUserIdLabel"></span> (HTTP PUT)</h3>
            <input type="hidden" id="editUserId" />

            <div class="modal-grid">
                <div class="map-field">
                    <label for="editFirstName">First Name *</label>
                    <input type="text" id="editFirstName" class="map-input" />
                </div>
                <div class="map-field">
                    <label for="editLastName">Last Name *</label>
                    <input type="text" id="editLastName" class="map-input" />
                </div>
                <div class="map-field">
                    <label for="editAge">Age</label>
                    <input type="number" id="editAge" class="map-input" min="1" max="120" />
                </div>
                <div class="map-field">
                    <label for="editGender">Gender</label>
                    <select id="editGender" class="map-input">
                        <option value="female">female</option>
                        <option value="male">male</option>
                        <option value="other">other</option>
                    </select>
                </div>
                <div class="map-field">
                    <label for="editCity">City</label>
                    <input type="text" id="editCity" class="map-input" />
                </div>
                <div class="map-field">
                    <label for="editTitle">Job Title</label>
                    <input type="text" id="editTitle" class="map-input" />
                </div>
                <div class="map-field full">
                    <label for="editCompanyName">Company Name</label>
                    <input type="text" id="editCompanyName" class="map-input" />
                </div>
            </div>

            <div id="editModalStatus" class="map-status"></div>

            <div class="modal-actions">
                <button type="button" id="btnCancelUserEdit" class="map-btn map-btn-secondary">Cancel</button>
                <button type="button" id="btnSaveUserEdit" class="map-btn">Save Changes (PUT)</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        (function () {
            var usersData = [];
            var selectedUserId = null;

            function escapeHtml(text) {
                return $("<div>").text(text == null ? "" : String(text)).html();
            }

            function findUserById(id) {
                for (var i = 0; i < usersData.length; i++) {
                    if (usersData[i].id === id) return usersData[i];
                }
                return null;
            }

            function renderTable() {
                var $tbody = $("#usersTableBody");

                if (!usersData || usersData.length === 0) {
                    $tbody.html('<tr><td colspan="9" style="color:#64748b;">No users found.</td></tr>');
                    return;
                }

                var html = "";
                for (var i = 0; i < usersData.length; i++) {
                    var u = usersData[i];
                    var city = (u.address && u.address.city) ? u.address.city : "-";
                    var compName = (u.company && u.company.name) ? u.company.name : "-";
                    var compTitle = (u.company && u.company.title) ? u.company.title : "-";
                    var rowClass = (u.id === selectedUserId) ? ' class="row-selected"' : "";

                    html +=
                        "<tr" + rowClass + " data-id='" + u.id + "'>" +
                            "<td><strong>" + escapeHtml(u.id) + "</strong></td>" +
                            "<td>" + escapeHtml(u.firstName) + "</td>" +
                            "<td>" + escapeHtml(u.lastName) + "</td>" +
                            "<td>" + escapeHtml(u.age) + "</td>" +
                            "<td>" + escapeHtml(u.gender) + "</td>" +
                            "<td>" + escapeHtml(city) + "</td>" +
                            "<td>" + escapeHtml(compName) + "</td>" +
                            "<td>" + escapeHtml(compTitle) + "</td>" +
                            "<td>" +
                                "<div class='row-actions'>" +
                                    "<button type='button' class='btn-pin' data-id='" + u.id + "'>Map</button>" +
                                    "<button type='button' class='btn-update' data-id='" + u.id + "'>Update</button>" +
                                    "<button type='button' class='btn-delete' data-id='" + u.id + "' title='Delete User'>&times;</button>" +
                                "</div>" +
                            "</td>" +
                        "</tr>";
                }

                $tbody.html(html);
            }

            // 1. SEND LAT & LNG TO C# -> GOOGLE MAPS -> DISPLAY MAP
            function showUserOnMap(user) {
                if (!user || !user.address || !user.address.coordinates) return;

                selectedUserId = user.id;
                renderTable();

                var lat = Number(user.address.coordinates.lat);
                var lng = Number(user.address.coordinates.lng);
                var fullName = user.firstName + " " + user.lastName;
                var city = user.address.city || "";

                var $mapStatus = $("#mapStatus");
                $mapStatus.removeClass("ok err").text("Requesting Google Map for " + fullName + "...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/apiMap.aspx/LoadUserMap") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({
                        lat: lat,
                        lng: lng,
                        userName: fullName,
                        city: city
                    }),
                    success: function(res) {
                        var data = res.d;
                        if (!data || !data.Success) {
                            $mapStatus.addClass("err").text(data ? data.Message : "Could not load map.");
                            return;
                        }

                        $("#googleMapFrame").attr("src", data.MapEmbedUrl);
                        $("#mapSelectedLabel").html(
                            "<strong>Selected:</strong> " + escapeHtml(fullName) +
                            " &mdash; " + escapeHtml(data.ResolvedAddress || city)
                        );
                        $("#mapCoordBadge").text("Lat: " + data.Lat.toFixed(5) + " | Lng: " + data.Lng.toFixed(5));
                        $mapStatus.addClass("ok").text(data.Message);
                    },
                    error: function(xhr) {
                        $mapStatus.addClass("err").text("Map AJAX Error (" + xhr.status + "): " + xhr.statusText);
                    }
                });
            }

            // 2. GET USERS FROM C# BACKEND
            function fetchUsers() {
                var keyword = $.trim($("#txtSearchUser").val());
                var limit = parseInt($("#txtUserLimit").val(), 10) || 15;

                var $btn = $("#btnFetchUsers");
                var $status = $("#fetchStatus");

                $btn.prop("disabled", true).text("Fetching...");
                $status.removeClass("ok err").text("Fetching users from dummyjson.com via C#...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/apiMap.aspx/FetchUsers") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({
                        searchKeyword: keyword,
                        maxItems: limit
                    }),
                    success: function(res) {
                        var data = res.d;
                        var $badge = $("#dataSourceBadge");
                        if (data.DataSource === "Live API") {
                            $badge.removeClass("offline").addClass("live").text("Live API").show();
                        } else {
                            $badge.removeClass("live").addClass("offline").text("Local File (Offline)").show();
                        }
                        if (!data || !data.Success) {
                            $status.addClass("err").text(data ? data.Message : "Failed to load users.");
                            return;
                        }

                        usersData = data.Users || [];
                        $status.addClass("ok").text(data.Message);
                        renderTable();

                        // Automatically show first user on Google Maps
                        if (usersData.length > 0) {
                            showUserOnMap(usersData[0]);
                        }
                    },
                    error: function (xhr) {
                        $status.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                    },
                    complete: function () {
                        $btn.prop("disabled", false).text("Fetch Users");
                    }
                });
            }

            // 3. UPDATE USER (PUT)
            function openEditModal(id) {
                var u = findUserById(id);
                if (!u) return;

                $("#editUserId").val(u.id);
                $("#editUserIdLabel").text(u.id);
                $("#editFirstName").val(u.firstName || "");
                $("#editLastName").val(u.lastName || "");
                $("#editAge").val(u.age || "");
                $("#editGender").val((u.gender || "female").toLowerCase());
                $("#editCity").val(u.address ? (u.address.city || "") : "");
                $("#editCompanyName").val(u.company ? (u.company.name || "") : "");
                $("#editTitle").val(u.company ? (u.company.title || "") : "");

                $("#editModalStatus").removeClass("ok err").text("");
                $("#userEditBackdrop").addClass("open");
            }

            function closeEditModal() {
                $("#userEditBackdrop").removeClass("open");
            }

            function saveUserUpdate() {
                var id = parseInt($("#editUserId").val(), 10);
                var firstName = $.trim($("#editFirstName").val());
                var lastName = $.trim($("#editLastName").val());
                var age = parseInt($("#editAge").val(), 10) || 0;
                var gender = $("#editGender").val();
                var city = $.trim($("#editCity").val());
                var companyName = $.trim($("#editCompanyName").val());
                var title = $.trim($("#editTitle").val());

                var $btn = $("#btnSaveUserEdit");
                var $modalStatus = $("#editModalStatus");
                var $tableStatus = $("#tableStatus");

                if (!firstName || !lastName) {
                    $modalStatus.removeClass("ok").addClass("err").text("First Name and Last Name are required.");
                    return;
                }

                $btn.prop("disabled", true).text("Updating...");
                $modalStatus.removeClass("ok err").text("Sending HTTP PUT via C# backend...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/apiMap.aspx/UpdateUser") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({
                        id: id,
                        firstName: firstName,
                        lastName: lastName,
                        age: age,
                        gender: gender,
                        city: city,
                        companyName: companyName,
                        title: title
                    }),
                    success: function (res) {
                        var data = res.d;
                        if (!data || !data.Success || !data.User) {
                            $modalStatus.addClass("err").text(data ? data.Message : "Update failed.");
                            return;
                        }

                        // Preserve original coordinates when replacing row data
                        for (var i = 0; i < usersData.length; i++) {
                            if (usersData[i].id === id) {
                                var savedCoords = usersData[i].address ? usersData[i].address.coordinates : null;
                                usersData[i] = data.User;
                                if (!usersData[i].address) usersData[i].address = {};
                                usersData[i].address.coordinates = savedCoords;
                                break;
                            }
                        }

                        renderTable();
                        closeEditModal();
                        $tableStatus.removeClass("err").addClass("ok").text(data.Message);
                    },
                    error: function (xhr) {
                        $modalStatus.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                    },
                    complete: function () {
                        $btn.prop("disabled", false).text("Save Changes (PUT)");
                    }
                });
            }

            // 4. DELETE USER (DELETE)
            function deleteUser(id, $btn) {
                if (!window.confirm("Delete User #" + id + "?")) return;

                var $tableStatus = $("#tableStatus");
                $btn.prop("disabled", true);
                $tableStatus.removeClass("ok err").text("Sending HTTP DELETE for User #" + id + "...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/apiMap.aspx/DeleteUser") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ id: id }),
                    success: function (res) {
                        var data = res.d;
                        if (!data || !data.Success) {
                            $tableStatus.addClass("err").text(data ? data.Message : "Delete failed.");
                            $btn.prop("disabled", false);
                            return;
                        }

                        usersData = usersData.filter(function (u) { return u.id !== id; });
                        renderTable();
                        $tableStatus.removeClass("err").addClass("ok").text(data.Message);

                        if (selectedUserId === id && usersData.length > 0) {
                            showUserOnMap(usersData[0]);
                        }
                    },
                    error: function (xhr) {
                        $tableStatus.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                        $btn.prop("disabled", false);
                    }
                });
            }

            $(document).ready(function () {
                $("#btnFetchUsers").on("click", fetchUsers);
                $("#btnSaveUserEdit").on("click", saveUserUpdate);
                $("#btnCancelUserEdit").on("click", closeEditModal);

                $("#userEditBackdrop").on("click", function (e) {
                    if (e.target === this) closeEditModal();
                });

                $("#txtSearchUser, #txtUserLimit").on("keydown", function (e) {
                    if (e.key === "Enter") {
                        e.preventDefault();
                        fetchUsers();
                    }
                });

                // Delegated clicks for Map, Update, and Delete buttons in each table row
                $("#usersTableBody").on("click", ".btn-pin", function () {
                    var id = parseInt($(this).attr("data-id"), 10);
                    var user = findUserById(id);
                    if (user) {
                        showUserOnMap(user);
                        window.scrollTo({ top: 0, behavior: "smooth" });
                    }
                });

                $("#usersTableBody").on("click", ".btn-update", function () {
                    var id = parseInt($(this).attr("data-id"), 10);
                    openEditModal(id);
                });

                $("#usersTableBody").on("click", ".btn-delete", function () {
                    var $btn = $(this);
                    var id = parseInt($btn.attr("data-id"), 10);
                    deleteUser(id, $btn);
                });

                // Automatically switch back to Live API as soon as internet is re-enabled
                window.addEventListener("online", function() {
                    $("#fetchStatus").removeClass("err").addClass("ok")
                        .text("Internet restored! Re-fetching live data from API...");
                    window.setTimeout(fetchUsers, 1500);
                });

                // Immediately load from local .txt cache if internet drops
                window.addEventListener("offline", function() {
                    $("#dataSourceBadge").removeClass("live").addClass("offline").text("Offline Mode").show();
                    fetchUsers();
                });

                // Auto-fetch users when the page opens
                fetchUsers();
            });
        })();
    </script>

</asp:Content>