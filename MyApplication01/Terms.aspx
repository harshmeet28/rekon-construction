
<%@ Page Title="Terms and Conditions" Language="C#" MasterPageFile="~/Auth.Master" AutoEventWireup="true" CodeBehind="Terms.aspx.cs" Inherits="MyApplication01.Terms" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        .terms-wrapper {
            max-width: 1000px;
            margin: 40px auto;
            padding: 35px;
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            color: #333;
            line-height: 1.7;
        }

        .terms-wrapper h1 {
            color: #183b56;
            font-size: 32px;
            margin-bottom: 10px;
        }

        .terms-wrapper .subtitle {
            color: #777;
            margin-bottom: 30px;
        }

        .terms-wrapper h2 {
            color: #183b56;
            font-size: 20px;
            margin-top: 25px;
            margin-bottom: 8px;
        }

        .terms-wrapper p,
        .terms-wrapper li {
            font-size: 15px;
        }

        .terms-wrapper ul {
            padding-left: 25px;
        }

        .terms-wrapper .back-link {
            display: inline-block;
            margin-top: 25px;
            padding: 10px 22px;
            background: #183b56;
            color: white;
            text-decoration: none;
            border-radius: 6px;
        }

        .terms-wrapper .back-link:hover {
            background: #245574;
        }

        @media(max-width: 600px) {
            .terms-wrapper {
                margin: 20px 12px;
                padding: 22px;
            }

            .terms-wrapper h1 {
                font-size: 26px;
            }
        }
    </style>

    <div class="terms-wrapper">

        <h1>Terms and Conditions</h1>

        <p class="subtitle">
            REKON Construction | Last Updated: 13 November 2026
        </p>

        <p>
            Welcome to REKON Construction. By accessing or using our website
            and services, you agree to comply with these Terms and Conditions.
            Please read them carefully before using our website.
        </p>

        <h2>1. Acceptance of Terms</h2>
        <p>
            By registering an account, logging in, or using this website,
            you acknowledge that you have read and understood these Terms
            and agree to follow them.
        </p>

        <h2>2. User Registration and Account</h2>
        <ul>
            <li>You must provide accurate and complete registration information.</li>
            <li>You are responsible for maintaining the confidentiality of your account credentials.</li>
            <li>You must not share your password or OTP with anyone.</li>
            <li>You must notify the website administrator if you suspect unauthorized access to your account.</li>
            <li>REKON Construction may suspend accounts that violate these terms.</li>
        </ul>

        <h2>3. Acceptable Use</h2>
        <p>
            You agree not to misuse this website, attempt unauthorized access,
            interfere with its operation, upload harmful content, or use the
            website for unlawful activities.
        </p>

        <h2>4. Website Information</h2>
        <p>
            Information displayed on this website is provided for general
            informational purposes. Project details, images, descriptions,
            and other content may be updated or changed without prior notice.
        </p>

        <h2>5. Intellectual Property</h2>
        <p>
            Unless otherwise stated, the website's text, graphics, logos,
            images, and design elements belong to REKON Construction or
            their respective owners. You may not reproduce or distribute
            this material without appropriate permission.
        </p>

        <h2>6. Privacy and Personal Information</h2>
        <p>
            Personal information submitted through registration or other
            website forms will be handled according to the applicable
            privacy practices of REKON Construction. Please review our
            Privacy Policy for further information.
        </p>

        <h2>7. Account Security</h2>
        <p>
            You are responsible for activities performed through your account.
            REKON Construction will take reasonable steps to protect account
            information, but users should also use strong passwords and
            keep verification codes confidential.
        </p>

        <h2>8. Limitation of Liability</h2>
        <p>
            To the extent permitted by applicable law, REKON Construction
            shall not be liable for losses arising from temporary website
            interruptions, unauthorized account access caused by user
            negligence, or reliance on general website information.
        </p>

        <h2>9. Changes to These Terms</h2>
        <p>
            REKON Construction may revise these Terms and Conditions from
            time to time. Updated terms will be published on this page.
            Continued use of the website after changes are published
            constitutes acceptance of the revised terms, where permitted by law.
        </p>

        <h2>10. Contact Information</h2>
        <p>
            If you have questions about these Terms and Conditions,
            please contact the REKON Construction website administrator
            through the available contact channels.
        </p>

        <a href="Register.aspx?step=3" class="back-link">
            Back to Account Details
        </a>

    </div>

</asp:Content>
