<%@ Page Title="API Explorer" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="ApiExplorer.aspx.cs" Inherits="MyApplication01.ApiExplorer" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .api-card {
            background: #fff;
            border: 1px solid #dbe7e3;
            border-radius: 14px;
            padding: 26px;
            margin-bottom: 22px;
            box-shadow: 0 6px 20px rgba(3, 47, 53, .05);
        }
        .api-card h2 {
            margin: 0 0 6px;
            color: #032f35;
            font-size: 22px;
        }
        .api-sub {
            margin: 0 0 22px;
            color: #5b7672;
            font-size: 13.5px;
        }
        .api-controls {
            display: grid;
            grid-template-columns: 1fr 1.6fr 120px auto;
            gap: 14px;
            align-items: end;
        }
        .api-controls-post {
            display: grid;
            grid-template-columns: 120px 1fr 1.6fr auto;
            gap: 14px;
            align-items: end;
        }
        .api-field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #183b3a;
            margin-bottom: 6px;
        }
        .api-input {
            width: 100%;
            height: 42px;
            padding: 0 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13.5px;
            outline: none;
        }
        .api-input:focus {
            border-color: #10b995;
            box-shadow: 0 0 0 3px rgba(16, 185, 149, .14);
        }
        .api-btn {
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
        .api-btn:hover { background: #10b995; }
        .api-btn:disabled { background: #94a3b8; cursor: not-allowed; }
        .api-btn-secondary {
            background: #e2ece9;
            color: #183b3a;
        }
        .api-btn-secondary:hover { background: #cbd9d5; }
        .api-status {
            margin-top: 14px;
            font-size: 13px;
            font-weight: 700;
            min-height: 20px;
        }
        .api-status.ok { color: #057a55; }
        .api-status.err { color: #b91c1c; }
        .api-textarea {
            width: 100%;
            min-height: 230px;
            padding: 14px;
            border: 1px solid #cbd9d5;
            border-radius: 10px;
            font-family: Consolas, monospace;
            font-size: 13px;
            line-height: 1.6;
            color: #0f172a;
            background: #f8fbfa;
            resize: vertical;
        }
        .api-table-wrap { overflow-x: auto; margin-top: 14px; }
        .api-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }
        .api-table th, .api-table td {
            text-align: left;
            padding: 11px 12px;
            border-bottom: 1px solid #e2ece9;
            vertical-align: top;
        }
        .api-table th {
            background: #032f35;
            color: #e8fff7;
            font-weight: 700;
        }
        .api-table tr:hover td { background: #f3f9f7; }
        .api-table tr.row-highlight td { background: #ecfdf5; }

        /* ROW ACTION BUTTONS */
        .row-actions {
            display: flex;
            align-items: center;
            gap: 8px;
            white-space: nowrap;
        }
        .btn-row-update {
            padding: 6px 12px;
            border: 1px solid #0b655b;
            border-radius: 6px;
            background: #ecfdf5;
            color: #065f46;
            font-size: 12px;
            font-weight: 700;
            cursor: pointer;
            transition: all .2s ease;
        }
        .btn-row-update:hover {
            background: #0b655b;
            color: #fff;
        }
        .btn-row-delete {
            width: 30px;
            height: 30px;
            border: 1px solid #fca5a5;
            border-radius: 6px;
            background: #fef2f2;
            color: #b91c1c;
            font-size: 16px;
            font-weight: 800;
            line-height: 1;
            cursor: pointer;
            transition: all .2s ease;
        }
        .btn-row-delete:hover {
            background: #dc2626;
            border-color: #dc2626;
            color: #fff;
        }
        .btn-row-delete:disabled,
        .btn-row-update:disabled {
            opacity: .5;
            cursor: not-allowed;
        }

        /* EDIT MODAL */
        .api-modal-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(3, 47, 53, .55);
            z-index: 9999;
            align-items: center;
            justify-content: center;
            padding: 18px;
        }
        .api-modal-backdrop.open { display: flex; }
        .api-modal {
            width: 100%;
            max-width: 520px;
            background: #fff;
            border-radius: 14px;
            padding: 26px;
            box-shadow: 0 24px 48px rgba(0, 0, 0, .22);
        }
        .api-modal h3 {
            margin: 0 0 16px;
            color: #032f35;
            font-size: 20px;
        }
        .api-modal-field { margin-bottom: 14px; }
        .api-modal-field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #183b3a;
            margin-bottom: 6px;
        }
        .api-modal-textarea {
            width: 100%;
            min-height: 100px;
            padding: 10px 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-family: inherit;
            font-size: 13.5px;
            resize: vertical;
            outline: none;
        }
        .api-modal-textarea:focus {
            border-color: #10b995;
            box-shadow: 0 0 0 3px rgba(16, 185, 149, .14);
        }
        .api-modal-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 18px;
        }

        @media (max-width: 820px) {
            .api-controls,
            .api-controls-post { grid-template-columns: 1fr; }
        }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <!-- GET CARD -->
    <div class="api-card">
        <h2>Dummy API Integration (GET)</h2>
        <p class="api-sub">
            Fetches live JSON data from <code>GET jsonplaceholder.typicode.com/posts</code> via C# <code>DummyApiService</code>.
        </p>

        <div class="api-controls">
            <div class="api-field">
                <label for="txtUserId">User ID (1&ndash;10, optional)</label>
                <input type="text" id="txtUserId" class="api-input" placeholder="All users" />
            </div>

            <div class="api-field">
                <label for="txtKeyword">Keyword Filter (optional)</label>
                <input type="text" id="txtKeyword" class="api-input" placeholder="e.g., qui, aut, dolorem" />
            </div>

            <div class="api-field">
                <label for="txtLimit">Max Rows</label>
                <input type="number" id="txtLimit" class="api-input" value="10" min="1" max="50" />
            </div>

            <button type="button" id="btnFetchApi" class="api-btn">Fetch API Data</button>
        </div>

        <div id="apiStatus" class="api-status"></div>
    </div>

    <!-- POST CARD -->
    <div class="api-card">
        <h2>Create New Post (POST)</h2>
        <p class="api-sub">
            Creates a post via <code>POST jsonplaceholder.typicode.com/posts</code> and assigns a unique sequential ID.
        </p>

        <div class="api-controls-post">
            <div class="api-field">
                <label for="txtPostUserId">User ID</label>
                <input type="number" id="txtPostUserId" class="api-input" value="1" min="1" max="10" />
            </div>

            <div class="api-field">
                <label for="txtPostTitle">Post Title *</label>
                <input type="text" id="txtPostTitle" class="api-input" placeholder="Enter post title" />
            </div>

            <div class="api-field">
                <label for="txtPostBody">Post Body *</label>
                <input type="text" id="txtPostBody" class="api-input" placeholder="Enter post description" />
            </div>

            <button type="button" id="btnCreatePost" class="api-btn">Send POST API</button>
        </div>

        <div id="postApiStatus" class="api-status"></div>
    </div>

    <!-- TEXTBOX OUTPUT -->
    <div class="api-card">
        <h2>Fetched List Output (TextBox)</h2>
        <p class="api-sub">Automatically stays synced after GET, POST, PUT, and DELETE operations.</p>

        <asp:TextBox
            ID="txtApiOutput"
            runat="server"
            TextMode="MultiLine"
            CssClass="api-textarea"
            ReadOnly="true"
            placeholder="Click 'Fetch API Data' or 'Send POST API' to load records here..." />
    </div>

    <!-- TABLE OUTPUT -->
    <div class="api-card">
        <h2>Structured List View</h2>
        <div id="actionStatus" class="api-status" style="margin-top:0;margin-bottom:10px;"></div>
        <div class="api-table-wrap">
            <table class="api-table">
                <thead>
                    <tr>
                        <th style="width:70px;">ID</th>
                        <th style="width:85px;">User ID</th>
                        <th style="width:260px;">Title</th>
                        <th>Body</th>
                        <th style="width:130px;">Actions</th>
                    </tr>
                </thead>
                <tbody id="apiTableBody">
                    <tr>
                        <td colspan="5" style="color:#64748b;">No data fetched yet.</td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>

    <!-- UPDATE MODAL -->
    <div id="editModalBackdrop" class="api-modal-backdrop">
        <div class="api-modal">
            <h3>Update Post #<span id="editPostIdLabel"></span> (HTTP PUT)</h3>
            <input type="hidden" id="editPostId" />

            <div class="api-modal-field">
                <label for="editPostUserId">User ID</label>
                <input type="number" id="editPostUserId" class="api-input" min="1" max="10" />
            </div>

            <div class="api-modal-field">
                <label for="editPostTitle">Title *</label>
                <input type="text" id="editPostTitle" class="api-input" />
            </div>

            <div class="api-modal-field">
                <label for="editPostBody">Body *</label>
                <textarea id="editPostBody" class="api-modal-textarea"></textarea>
            </div>

            <div id="editModalStatus" class="api-status"></div>

            <div class="api-modal-actions">
                <button type="button" id="btnCancelEdit" class="api-btn api-btn-secondary">Cancel</button>
                <button type="button" id="btnSaveEdit" class="api-btn">Save (PUT)</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        (function () {
            var postsData = [];

            function escapeHtml(text) {
                return $("<div>").text(text == null ? "" : String(text)).html();
            }

            function renderAll(highlightId) {
                var $outputBox = $("#<%= txtApiOutput.ClientID %>");
                var $tbody = $("#apiTableBody");

                if (!postsData || postsData.length === 0) {
                    $outputBox.val("No records available.");
                    $tbody.html('<tr><td colspan="5" style="color:#64748b;">No records available.</td></tr>');
                    return;
                }

                var lines = [];
                var rowsHtml = "";

                for (var i = 0; i < postsData.length; i++) {
                    var item = postsData[i];
                    var rowClass = (highlightId && item.id === highlightId) ? ' class="row-highlight"' : "";

                    lines.push(
                        "[" + (i + 1) + "] ID: " + item.id +
                        " | User: " + item.userId +
                        " | Title: " + item.title + "\n" +
                        "    " + (item.body || "").replace(/\n/g, " ")
                    );

                    rowsHtml +=
                        "<tr" + rowClass + " data-id='" + item.id + "'>" +
                        "<td><strong>" + escapeHtml(item.id) + "</strong></td>" +
                        "<td>" + escapeHtml(item.userId) + "</td>" +
                        "<td><strong>" + escapeHtml(item.title) + "</strong></td>" +
                        "<td>" + escapeHtml(item.body) + "</td>" +
                        "<td>" +
                        "<div class='row-actions'>" +
                        "<button type='button' class='btn-row-update' data-id='" + item.id + "'>Update</button>" +
                        "<button type='button' class='btn-row-delete' data-id='" + item.id + "' title='Delete Post'>&times;</button>" +
                        "</div>" +
                        "</td>" +
                        "</tr>";
                }

                $outputBox.val(lines.join("\n------------------------------------------------------------\n"));
                $tbody.html(rowsHtml);
            }

            // 1. GET
            function fetchFromBackend() {
                var userId = $.trim($("#txtUserId").val());
                var keyword = $.trim($("#txtKeyword").val());
                var limit = parseInt($("#txtLimit").val(), 10) || 10;

                var $btn = $("#btnFetchApi");
                var $status = $("#apiStatus");

                $btn.prop("disabled", true).text("Fetching...");
                $status.removeClass("ok err").text("Calling C# backend (GET)...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/ApiExplorer.aspx/FetchDummyPosts") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({
                        userIdFilter: userId,
                        searchKeyword: keyword,
                        maxItems: limit
                    }),
                    success: function (res) {
                        var data = res.d;
                        if (!data || !data.Success) {
                            $status.addClass("err").text(data ? data.Message : "Invalid response from server.");
                            return;
                        }
                        $status.addClass("ok").text(data.Message + " (" + data.SourceUrl + ")");
                        postsData = data.Items || [];
                        renderAll();
                    },
                    error: function (xhr) {
                        $status.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                    },
                    complete: function () {
                        $btn.prop("disabled", false).text("Fetch API Data");
                    }
                });
            }

            // 2. POST
            function createPostViaBackend() {
                var userId = parseInt($("#txtPostUserId").val(), 10) || 1;
                var title = $.trim($("#txtPostTitle").val());
                var body = $.trim($("#txtPostBody").val());

                var $btn = $("#btnCreatePost");
                var $status = $("#postApiStatus");

                if (!title || !body) {
                    $status.removeClass("ok").addClass("err").text("Please enter both Title and Body.");
                    return;
                }

                $btn.prop("disabled", true).text("Sending...");
                $status.removeClass("ok err").text("Calling C# backend (POST)...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/ApiExplorer.aspx/CreateDummyPost") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({
                        userId: userId,
                        title: title,
                        body: body
                    }),
                    success: function (res) {
                        var data = res.d;
                        if (!data || !data.Success || !data.CreatedPost) {
                            $status.addClass("err").text(data ? data.Message : "POST request failed.");
                            return;
                        }

                        $status.addClass("ok").text(data.Message);
                        postsData.unshift(data.CreatedPost);
                        renderAll(data.CreatedPost.id);

                        $("#txtPostTitle").val("");
                        $("#txtPostBody").val("");
                    },
                    error: function (xhr) {
                        $status.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                    },
                    complete: function () {
                        $btn.prop("disabled", false).text("Send POST API");
                    }
                });
            }

            // 3. PUT (Open Modal + Save)
            function openEditModal(id) {
                var post = null;
                for (var i = 0; i < postsData.length; i++) {
                    if (postsData[i].id === id) {
                        post = postsData[i];
                        break;
                    }
                }
                if (!post) return;

                $("#editPostId").val(post.id);
                $("#editPostIdLabel").text(post.id);
                $("#editPostUserId").val(post.userId);
                $("#editPostTitle").val(post.title);
                $("#editPostBody").val(post.body);
                $("#editModalStatus").removeClass("ok err").text("");
                $("#editModalBackdrop").addClass("open");
            }

            function closeEditModal() {
                $("#editModalBackdrop").removeClass("open");
            }

            function saveEditViaBackend() {
                var id = parseInt($("#editPostId").val(), 10);
                var userId = parseInt($("#editPostUserId").val(), 10) || 1;
                var title = $.trim($("#editPostTitle").val());
                var body = $.trim($("#editPostBody").val());

                var $btn = $("#btnSaveEdit");
                var $modalStatus = $("#editModalStatus");
                var $actionStatus = $("#actionStatus");

                if (!title || !body) {
                    $modalStatus.removeClass("ok").addClass("err").text("Title and Body are required.");
                    return;
                }

                $btn.prop("disabled", true).text("Updating...");
                $modalStatus.removeClass("ok err").text("Sending HTTP PUT via C# backend...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/ApiExplorer.aspx/UpdateDummyPost") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({
                        id: id,
                        userId: userId,
                        title: title,
                        body: body
                    }),
                    success: function (res) {
                        var data = res.d;
                        if (!data || !data.Success || !data.UpdatedPost) {
                            $modalStatus.addClass("err").text(data ? data.Message : "PUT request failed.");
                            return;
                        }

                        for (var i = 0; i < postsData.length; i++) {
                            if (postsData[i].id === id) {
                                postsData[i] = data.UpdatedPost;
                                break;
                            }
                        }

                        renderAll(id);
                        closeEditModal();
                        $actionStatus.removeClass("err").addClass("ok").text(data.Message);
                    },
                    error: function (xhr) {
                        $modalStatus.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                    },
                    complete: function () {
                        $btn.prop("disabled", false).text("Save (PUT)");
                    }
                });
            }

            // 4. DELETE
            function deletePostViaBackend(id, $btn) {
                if (!window.confirm("Are you sure you want to delete Post #" + id + "?")) {
                    return;
                }

                var $actionStatus = $("#actionStatus");
                $btn.prop("disabled", true);
                $actionStatus.removeClass("ok err").text("Sending HTTP DELETE for Post #" + id + "...");

                $.ajax({
                    type: "POST",
                    url: "<%= ResolveUrl("~/ApiExplorer.aspx/DeleteDummyPost") %>",
                    contentType: "application/json; charset=utf-8",
                    dataType: "json",
                    data: JSON.stringify({ id: id }),
                    success: function (res) {
                        var data = res.d;
                        if (!data || !data.Success) {
                            $actionStatus.addClass("err").text(data ? data.Message : "DELETE request failed.");
                            $btn.prop("disabled", false);
                            return;
                        }

                        postsData = postsData.filter(function (item) {
                            return item.id !== id;
                        });

                        renderAll();
                        $actionStatus.removeClass("err").addClass("ok").text(data.Message);
                    },
                    error: function (xhr) {
                        $actionStatus.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                        $btn.prop("disabled", false);
                    }
                });
            }

            $(document).ready(function () {
                $("#btnFetchApi").on("click", fetchFromBackend);
                $("#btnCreatePost").on("click", createPostViaBackend);
                $("#btnSaveEdit").on("click", saveEditViaBackend);
                $("#btnCancelEdit").on("click", closeEditModal);

                $("#editModalBackdrop").on("click", function (e) {
                    if (e.target === this) closeEditModal();
                });

                // Delegated clicks for dynamically created table rows
                $("#apiTableBody").on("click", ".btn-row-update", function () {
                    var id = parseInt($(this).attr("data-id"), 10);
                    openEditModal(id);
                });

                $("#apiTableBody").on("click", ".btn-row-delete", function () {
                    var $btn = $(this);
                    var id = parseInt($btn.attr("data-id"), 10);
                    deletePostViaBackend(id, $btn);
                });

                $("#txtUserId, #txtKeyword, #txtLimit").on("keydown", function (e) {
                    if (e.key === "Enter") {
                        e.preventDefault();
                        fetchFromBackend();
                    }
                });
            });
        })();
    </script>

</asp:Content>