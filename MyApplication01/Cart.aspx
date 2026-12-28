<%@ Page Title="Cart & Checkout" Language="C#" MasterPageFile="~/Dashboard.Master" AutoEventWireup="true" CodeBehind="Cart.aspx.cs" Inherits="MyApplication01.Cart" %>

<asp:Content ID="HeadSection" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .ct-layout {
            display: grid;
            grid-template-columns: 1.45fr 1fr;
            gap: 22px;
            align-items: start;
        }
        .ct-card {
            background: #fff;
            border: 1px solid #dbe7e3;
            border-radius: 14px;
            padding: 24px;
            box-shadow: 0 6px 20px rgba(3, 47, 53, .05);
        }
        .ct-card h2 { margin: 0 0 6px; color: #032f35; font-size: 20px; }
        .ct-sub { margin: 0 0 18px; color: #5b7672; font-size: 13px; }
        .ct-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            padding: 16px;
            border: 1px solid #e2ece9;
            border-radius: 12px;
            margin-bottom: 12px;
            background: #f9fcfb;
        }
        .ct-item-left { display: flex; gap: 14px; align-items: center; }
        .ct-thumb {
            width: 72px;
            height: 54px;
            border-radius: 8px;
            object-fit: cover;
            background: #032f35;
            flex-shrink: 0;
        }
        .ct-item h4 { margin: 0 0 4px; color: #032f35; font-size: 15.5px; }
        .ct-item-meta { font-size: 12px; color: #5b7672; line-height: 1.5; }
        .ct-item-right { text-align: right; white-space: nowrap; }
        .ct-price { display: block; font-size: 17px; font-weight: 800; color: #057a55; margin-bottom: 6px; }
        .ct-rem {
            padding: 5px 10px;
            border: 1px solid #fca5a5;
            border-radius: 6px;
            background: #fef2f2;
            color: #b91c1c;
            font-size: 11.5px;
            font-weight: 700;
            cursor: pointer;
        }
        .ct-rem:hover { background: #dc2626; color: #fff; border-color: #dc2626; }
        .ct-empty {
            text-align: center;
            padding: 36px 20px;
            color: #64748b;
        }
        .ct-coupon-row { display: flex; gap: 8px; margin-bottom: 10px; }
        .ct-input {
            flex: 1;
            height: 40px;
            padding: 0 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 13.5px;
            outline: none;
        }
        .ct-input:focus { border-color: #10b995; }
        .ct-btn-sm {
            height: 40px;
            padding: 0 16px;
            border: none;
            border-radius: 8px;
            background: #032f35;
            color: #fff;
            font-weight: 700;
            font-size: 13px;
            cursor: pointer;
        }
        .ct-btn-sm:hover { background: #10b995; }
        .ct-msg { font-size: 12.5px; font-weight: 700; min-height: 18px; margin-bottom: 12px; }
        .ct-msg.ok { color: #057a55; }
        .ct-msg.err { color: #b91c1c; }
        .ct-hint { font-size: 11.5px; color: #64748b; margin-bottom: 14px; }
        .ct-summary-row {
            display: flex;
            justify-content: space-between;
            padding: 8px 0;
            font-size: 13.5px;
            color: #334155;
            border-bottom: 1px dashed #e2ece9;
        }
        .ct-summary-wrap[data-intrastate="True"] #rowIgst,
        .ct-summary-wrap[data-intrastate="False"] #rowCgst,
        .ct-summary-wrap[data-intrastate="False"] #rowSgst {
            display: none;
        }
        .ct-summary-total {
            display: flex;
            justify-content: space-between;
            padding: 14px 0 8px;
            font-size: 18px;
            font-weight: 800;
            color: #032f35;
        }
        .ct-pay-methods {
            display: grid;
            grid-template-columns: repeat(2, 1fr);
            gap: 8px;
            margin: 14px 0;
        }
        .ct-pay-opt {
            display: flex;
            align-items: center;
            gap: 8px;
            padding: 10px 12px;
            border: 1px solid #cbd9d5;
            border-radius: 8px;
            font-size: 12.5px;
            font-weight: 700;
            cursor: pointer;
            background: #fff;
        }
        .ct-pay-opt.active { border-color: #10b995; background: #ecfdf5; color: #065f46; }
        .ct-emi-box {
            display: none;
            padding: 14px;
            border-radius: 10px;
            background: #f0fdfa;
            border: 1px solid #99f6e4;
            margin-bottom: 14px;
            font-size: 12.5px;
        }
        .ct-emi-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; margin-top: 8px; }
        .ct-pay-btn {
            width: 100%;
            height: 46px;
            border: none;
            border-radius: 10px;
            background: #075b55;
            color: #fff;
            font-size: 15px;
            font-weight: 800;
            cursor: pointer;
            margin-top: 10px;
            transition: background .2s ease;
        }
        .ct-pay-btn:hover { background: #10b995; }
        .ct-pay-btn:disabled { background: #94a3b8; cursor: not-allowed; }

        /* DUMMY RAZORPAY MODAL */
        .rzp-backdrop {
            display: none;
            position: fixed;
            inset: 0;
            background: rgba(15, 23, 42, .68);
            z-index: 9999;
            align-items: center;
            justify-content: center;
            padding: 16px;
        }
        .rzp-backdrop.open { display: flex; }
        .rzp-modal {
            width: 100%;
            max-width: 420px;
            background: #fff;
            border-radius: 14px;
            overflow: hidden;
            box-shadow: 0 28px 60px rgba(0, 0, 0, .35);
        }
        .rzp-head {
            background: linear-gradient(120deg, #0b2545, #134e6f);
            color: #fff;
            padding: 20px 22px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .rzp-brand { font-weight: 800; font-size: 17px; }
        .rzp-dev-pill {
            background: rgba(52, 211, 153, .2);
            color: #6ee7b7;
            border: 1px solid rgba(52, 211, 153, .45);
            font-size: 10.5px;
            font-weight: 800;
            padding: 3px 8px;
            border-radius: 999px;
            text-transform: uppercase;
        }
        .rzp-body { padding: 22px; }
        .rzp-amt {
            text-align: center;
            padding: 16px;
            background: #f8fafc;
            border: 1px solid #e2e8f0;
            border-radius: 10px;
            margin-bottom: 16px;
        }
        .rzp-amt small { color: #64748b; display: block; margin-bottom: 4px; }
        .rzp-amt strong { font-size: 28px; color: #0f172a; }
        .rzp-info { font-size: 12.5px; color: #475569; line-height: 1.65; margin-bottom: 18px; }
        .rzp-confirm {
            width: 100%;
            height: 44px;
            border: none;
            border-radius: 8px;
            background: #10b995;
            color: #fff;
            font-size: 14.5px;
            font-weight: 800;
            cursor: pointer;
            margin-bottom: 8px;
        }
        .rzp-confirm:hover { background: #059669; }
        .rzp-cancel {
            width: 100%;
            height: 38px;
            border: 1px solid #cbd5e1;
            border-radius: 8px;
            background: #fff;
            color: #475569;
            font-weight: 700;
            cursor: pointer;
        }
        @media (max-width: 920px) { .ct-layout { grid-template-columns: 1fr; } }
    </style>
</asp:Content>

<asp:Content ID="MainSection" ContentPlaceHolderID="MainContent" runat="server">

    <asp:Panel ID="pnlEmptyCart" runat="server" Visible="false" CssClass="ct-card ct-empty">
        <h2 style="margin-bottom:10px;">Your Cart is Empty</h2>
        <p style="margin-bottom:18px;">Add an architecture project booking or an agent membership plan to proceed to checkout.</p>
        <asp:HyperLink ID="lnkBrowse" runat="server" CssClass="ct-btn-sm" Style="display:inline-flex;align-items:center;text-decoration:none;padding:0 22px;" Text="Browse Catalog" />
    </asp:Panel>

    <asp:Panel ID="pnlCartContent" runat="server" Visible="false">
        <div class="ct-layout">

            <!-- LEFT: CART ITEMS -->
            <div class="ct-card">
                <h2>Checkout Cart (<%= CartCount %>)</h2>
                <p class="ct-sub">Review your items before confirming payment and generating your GST Tax Invoice.</p>

                <asp:Repeater ID="rptCart" runat="server" OnItemCommand="rptCart_ItemCommand">
                    <ItemTemplate>
                        <div class="ct-item">
                            <div class="ct-item-left">
                                <img class="ct-thumb" src='<%# ResolveThumb(Eval("ImageUrl"), Eval("ItemType")) %>' alt="Item" />
                                <div>
                                    <h4><%# Server.HtmlEncode(Convert.ToString(Eval("ItemTitle"))) %></h4>
                                    <div class="ct-item-meta">
                                        <span><%# Server.HtmlEncode(Convert.ToString(Eval("ItemType"))) %> &bull; <%# Server.HtmlEncode(Convert.ToString(Eval("Subtitle"))) %></span><br />
                                        <%# RenderItemExtra(Eval("ItemType"), Eval("EstimatedConstructionCostINR"), Eval("CancellationDeductionPct"), Eval("AutoRenew")) %>
                                    </div>
                                </div>
                            </div>
                            <div class="ct-item-right">
                                <span class="ct-price"><%# FormatInr(Eval("UnitPriceINR")) %></span>
                                <asp:Button ID="btnRemove" runat="server" Text="Remove" CssClass="ct-rem"
                                    CommandName="RemoveItem" CommandArgument='<%# Eval("CartItemId") %>' />
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>

            <!-- RIGHT: COUPONS, GST & PAYMENT -->
            <div class="ct-card ct-summary-wrap" data-intrastate="<%= IsIntraState %>">
                <h2>Order &amp; GST Summary</h2>
                <p class="ct-sub">Billing State: <strong><%= BillingState %></strong> (<%= IsIntraState ? "CGST 9% + SGST 9%" : "IGST 18%" %>)</p>

                <div class="ct-coupon-row">
                    <input type="text" id="txtCouponCode" class="ct-input" placeholder="Enter coupon code" style="text-transform:uppercase;" />
                    <button type="button" id="btnApplyCoupon" class="ct-btn-sm">Apply</button>
                </div>
                <div class="ct-hint">
                    Dev Coupons: <code>REKON10</code> (10% off projects), <code>BUILD2500</code> (₹2,500 off), <code>AGENT15</code> (15% off memberships)
                </div>
                <div id="couponMsg" class="ct-msg"></div>

                <div class="ct-summary-row"><span>Subtotal</span><strong id="sumSubtotal">₹0</strong></div>
                <div class="ct-summary-row" style="color:#057a55;"><span>Coupon Discount</span><strong id="sumDiscount">- ₹0</strong></div>
                <div class="ct-summary-row"><span>Taxable Amount</span><strong id="sumTaxable">₹0</strong></div>
                <div class="ct-summary-row" id="rowCgst"><span>CGST (9%)</span><strong id="sumCgst">₹0</strong></div>
                <div class="ct-summary-row" id="rowSgst"><span>SGST (9%)</span><strong id="sumSgst">₹0</strong></div>
                <div class="ct-summary-row" id="rowIgst"><span>IGST (18%)</span><strong id="sumIgst">₹0</strong></div>
                <div class="ct-summary-total"><span>Total Payable</span><span id="sumGrand">₹0</span></div>

                <label style="display:block;font-size:12px;font-weight:800;color:#032f35;margin-top:14px;">Select Payment Mode</label>
                <div class="ct-pay-methods" id="payMethods">
                    <label class="ct-pay-opt active"><input type="radio" name="payMethod" value="UPI" checked /> UPI / QR</label>
                    <label class="ct-pay-opt"><input type="radio" name="payMethod" value="CreditCard" /> Credit Card</label>
                    <label class="ct-pay-opt"><input type="radio" name="payMethod" value="DebitCard" /> Debit Card</label>
                    <label class="ct-pay-opt"><input type="radio" name="payMethod" value="NetBanking" /> NetBanking</label>
                    <% if (CartOrderType == "Project") { %>
                    <label class="ct-pay-opt" style="grid-column:1 / -1;"><input type="radio" name="payMethod" value="MortgageEMI" /> Mortgage / Construction EMI Plan (Pay Booking Fee Now)</label>
                    <% } %>
                </div>

                <!-- EMI CONFIGURATION (SHOWN WHEN MORTGAGE/EMI SELECTED) -->
                <div id="emiConfigBox" class="ct-emi-box">
                    <strong>Construction Loan / EMI Preference (Stamped on Booking)</strong>
                    <div class="ct-emi-grid">
                        <div>
                            <label style="display:block;font-size:11px;font-weight:700;margin-bottom:4px;">Down Payment %</label>
                            <select id="ddlEmiDown" class="ct-input" style="height:36px;">
                                <option value="15">15%</option>
                                <option value="20" selected>20%</option>
                                <option value="30">30%</option>
                                <option value="40">40%</option>
                            </select>
                        </div>
                        <div>
                            <label style="display:block;font-size:11px;font-weight:700;margin-bottom:4px;">Tenure</label>
                            <select id="ddlEmiYears" class="ct-input" style="height:36px;">
                                <option value="5">5 Years</option>
                                <option value="10">10 Years</option>
                                <option value="15" selected>15 Years</option>
                                <option value="20">20 Years</option>
                            </select>
                        </div>
                    </div>
                    <div id="emiCheckoutPreview" style="margin-top:10px;font-weight:700;color:#065f46;"></div>
                </div>

                <button type="button" id="btnOpenRazorpay" class="ct-pay-btn">
                    Pay with Razorpay (Dev) &rarr;
                </button>
            </div>

        </div>
    </asp:Panel>

    <!-- DUMMY RAZORPAY MODAL (NO REAL DETAILS REQUIRED) -->
    <div id="rzpBackdrop" class="rzp-backdrop">
        <div class="rzp-modal">
            <div class="rzp-head">
                <div>
                    <div class="rzp-brand">REKON Construction</div>
                    <small style="color:#cbd5e1;font-size:11.5px;">Razorpay Sandbox Checkout</small>
                </div>
                <span class="rzp-dev-pill">Dev Mode</span>
            </div>
            <div class="rzp-body">
                <div class="rzp-amt">
                    <small>Amount Payable (Incl. 18% GST)</small>
                    <strong id="rzpAmountDisplay">₹0</strong>
                </div>
                <div class="rzp-info">
                    <strong>Payment Mode:</strong> <span id="rzpMethodDisplay">UPI</span><br />
                    <strong>Mode Notice:</strong> Development simulator active. No real card/UPI details are needed—click below to verify payment and generate your GST Tax Invoice immediately.
                </div>
                <div id="rzpStatus" class="ct-msg"></div>
                <button type="button" id="btnConfirmDummyPay" class="rzp-confirm">Confirm Payment (Success)</button>
                <button type="button" id="btnCancelDummyPay" class="rzp-cancel">Cancel</button>
            </div>
        </div>
    </div>

    <script type="text/javascript">
        (function () {
            var baseSubtotal = parseFloat("<%= CartSubtotalJson %>") || 0;
            var totalEstCost = parseFloat("<%= TotalEstimatedCostJson %>") || 0;
            var orderType = "<%= System.Web.HttpUtility.JavaScriptStringEncode(CartOrderType) %>";
            var isIntraState = "<%= IsIntraState %>".toLowerCase() === "true";

            var appliedCoupon = "";
            var appliedDiscount = 0;
            var currentGrandTotal = 0;
            var computedMonthlyEmi = 0;

            function fmt(n) {
                return "₹" + Number(n || 0).toLocaleString("en-IN", { minimumFractionDigits: 2, maximumFractionDigits: 2 });
            }

            function recalcTotals() {
                var taxable = Math.max(0, baseSubtotal - appliedDiscount);
                var totalTax = Math.round(taxable * 18) / 100;
                var cgst = isIntraState ? Math.round((totalTax / 2) * 100) / 100 : 0;
                var sgst = isIntraState ? Math.round((totalTax - cgst) * 100) / 100 : 0;
                var igst = isIntraState ? 0 : totalTax;
                currentGrandTotal = taxable + totalTax;

                $("#sumSubtotal").text(fmt(baseSubtotal));
                $("#sumDiscount").text("- " + fmt(appliedDiscount));
                $("#sumTaxable").text(fmt(taxable));
                $("#sumCgst").text(fmt(cgst));
                $("#sumSgst").text(fmt(sgst));
                $("#sumIgst").text(fmt(igst));
                $("#sumGrand").text(fmt(currentGrandTotal));
            }

            function recalcCheckoutEmi() {
                if (totalEstCost <= 0) return;
                var downPct = parseFloat($("#ddlEmiDown").val()) || 20;
                var years = parseInt($("#ddlEmiYears").val(), 10) || 15;
                var principal = Math.max(0, totalEstCost - baseSubtotal) * (1 - downPct / 100);
                var r = (8.75 / 12) / 100;
                var n = years * 12;
                computedMonthlyEmi = Math.round((principal * r * Math.pow(1 + r, n)) / (Math.pow(1 + r, n) - 1));
                $("#emiCheckoutPreview").text("Estimated EMI @ 8.75% p.a.: ₹" + computedMonthlyEmi.toLocaleString("en-IN") + "/month for " + n + " months");
            }

            $(document).ready(function () {
                if (baseSubtotal <= 0) return;
                recalcTotals();
                recalcCheckoutEmi();

                $("input[name='payMethod']").on("change", function () {
                    $(".ct-pay-opt").removeClass("active");
                    $(this).closest(".ct-pay-opt").addClass("active");
                    if ($(this).val() === "MortgageEMI") {
                        $("#emiConfigBox").slideDown(150);
                        recalcCheckoutEmi();
                    } else {
                        $("#emiConfigBox").slideUp(150);
                    }
                });

                $("#ddlEmiDown, #ddlEmiYears").on("change", recalcCheckoutEmi);

                // Validate Coupon via AJAX -> sp_ValidateCoupon
                $("#btnApplyCoupon").on("click", function () {
                    var code = $.trim($("#txtCouponCode").val()).toUpperCase();
                    var $msg = $("#couponMsg");
                    if (!code) {
                        appliedCoupon = "";
                        appliedDiscount = 0;
                        recalcTotals();
                        $msg.removeClass("ok").addClass("err").text("Enter a coupon code.");
                        return;
                    }

                    $.ajax({
                        type: "POST",
                        url: "<%= ResolveUrl("~/Cart.aspx/ApplyCoupon") %>",
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        data: JSON.stringify({ code: code }),
                        success: function (res) {
                            var data = res.d;
                            if (data && data.IsValid) {
                                appliedCoupon = code;
                                appliedDiscount = Number(data.DiscountINR) || 0;
                                $msg.removeClass("err").addClass("ok").text(data.Message + " Saved " + fmt(appliedDiscount));
                            } else {
                                appliedCoupon = "";
                                appliedDiscount = 0;
                                $msg.removeClass("ok").addClass("err").text(data ? data.Message : "Invalid coupon.");
                            }
                            recalcTotals();
                        },
                        error: function (xhr) {
                            $msg.removeClass("ok").addClass("err").text("Coupon check failed (" + xhr.status + ").");
                        }
                    });
                });

                // Open Dummy Razorpay Modal
                $("#btnOpenRazorpay").on("click", function () {
                    var method = $("input[name='payMethod']:checked").val() || "UPI";
                    $("#rzpAmountDisplay").text(fmt(currentGrandTotal));
                    $("#rzpMethodDisplay").text(method);
                    $("#rzpStatus").removeClass("ok err").text("");
                    $("#rzpBackdrop").addClass("open");
                });

                $("#btnCancelDummyPay").on("click", function () {
                    $("#rzpBackdrop").removeClass("open");
                });

                // Confirm Dummy Payment -> C# sp_CompleteDummyCheckout -> Redirect to Tax Invoice
                $("#btnConfirmDummyPay").on("click", function () {
                    var $btn = $(this);
                    var $status = $("#rzpStatus");
                    var method = $("input[name='payMethod']:checked").val() || "UPI";

                    var emiMonths = method === "MortgageEMI" ? (parseInt($("#ddlEmiYears").val(), 10) * 12) : 0;
                    var emiDown = method === "MortgageEMI" ? parseFloat($("#ddlEmiDown").val()) : 0;
                    var emiAmt = method === "MortgageEMI" ? computedMonthlyEmi : 0;

                    $btn.prop("disabled", true).text("Verifying Payment...");
                    $status.removeClass("ok err").text("Confirming transaction and generating GST invoice...");

                    $.ajax({
                        type: "POST",
                        url: "<%= ResolveUrl("~/Cart.aspx/CompleteDummyPayment") %>",
                        contentType: "application/json; charset=utf-8",
                        dataType: "json",
                        data: JSON.stringify({
                            couponCode: appliedCoupon,
                            paymentMethod: method,
                            emiTenureMonths: emiMonths,
                            emiDownPaymentPct: emiDown,
                            estimatedMonthlyEmi: emiAmt
                        }),
                        success: function (res) {
                            var data = res.d;
                            if (data && data.Success) {
                                $status.addClass("ok").text("Payment Confirmed! Redirecting to Tax Invoice...");
                                window.location.href = "<%= ResolveUrl("~/Invoice.aspx?id=") %>" + encodeURIComponent(data.InvoiceId);
                            } else {
                                $status.addClass("err").text(data ? data.Message : "Payment confirmation failed.");
                                $btn.prop("disabled", false).text("Confirm Payment (Success)");
                            }
                        },
                        error: function (xhr) {
                            $status.addClass("err").text("AJAX Error (" + xhr.status + "): " + xhr.statusText);
                            $btn.prop("disabled", false).text("Confirm Payment (Success)");
                        }
                    });
                });
            });
        })();
    </script>
</asp:Content>