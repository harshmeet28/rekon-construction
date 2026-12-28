
<%@ Page Title="Privacy Policy" Language="C#" MasterPageFile="~/Auth.Master" AutoEventWireup="true" CodeBehind="Privacy.aspx.cs" Inherits="MyApplication01.Privacy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <style>
        .privacy-wrapper {
            max-width: 1000px;
            margin: 40px auto;
            padding: 35px;
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            color: #333;
            line-height: 1.7;
        }

        .privacy-wrapper h1 {
            color: #183b56;
            font-size: 32px;
            margin-bottom: 10px;
        }

        .privacy-wrapper .subtitle {
            color: #777;
            margin-bottom: 30px;
        }

        .privacy-wrapper h2 {
            color: #183b56;
            font-size: 20px;
            margin-top: 25px;
            margin-bottom: 8px;
        }

        .privacy-wrapper p,
        .privacy-wrapper li {
            font-size: 15px;
        }

        .privacy-wrapper ul {
            padding-left: 25px;
        }

        .privacy-wrapper .back-link {
            display: inline-block;
            margin-top: 25px;
            padding: 10px 22px;
            background: #183b56;
            color: white;
            text-decoration: none;
            border-radius: 6px;
        }

        .privacy-wrapper .back-link:hover {
            background: #245574;
        }

        @media(max-width: 600px) {
            .privacy-wrapper {
                margin: 20px 12px;
                padding: 22px;
            }

            .privacy-wrapper h1 {
                font-size: 26px;
            }
        }
    </style>

    <div class="privacy-wrapper">

        <h1>Privacy Policy</h1>

        <p class="subtitle">
            REKON Construction | Last Updated: 13 November 2026
        </p>

        <p>
            At REKON Construction, we respect your privacy and are committed
            to handling your personal information responsibly. This Privacy
            Policy explains what information may be collected when you use
            our website, how it may be used, and how it may be protected.
        </p>

        <h2>1. Information We Collect</h2>
        <p>
            When you register or use our website, we may collect information
            such as:
        </p>
        <ul>
            <li>Full name</li>
            <li>Mobile phone number</li>
            <li>Email address</li>
            <li>Date of birth, if provided</li>
            <li>Gender and other registration details, if requested</li>
            <li>Account credentials and authentication information</li>
            <li>Information you submit through website forms or enquiries</li>
        </ul>

        <h2>2. How We Use Your Information</h2>
        <p>
            The information collected may be used for the following purposes:
        </p>
        <ul>
            <li>Creating and managing user accounts.</li>
            <li>Verifying user identity during login or account recovery.</li>
            <li>Responding to enquiries and requests.</li>
            <li>Providing relevant website services and information.</li>
            <li>Maintaining website security and preventing unauthorized access.</li>
            <li>Improving website functionality and user experience.</li>
        </ul>

        <h2>3. Password and Account Security</h2>
        <p>
            User passwords should be stored using secure password hashing
            techniques rather than as plain text. Account verification
            information, including OTPs, should be handled securely.
            You are responsible for keeping your login credentials and
            verification codes confidential.
        </p>

        <h2>4. Sharing of Information</h2>
        <p>
            We do not intend to sell your personal information. Information
            may be shared with authorized service providers or disclosed
            when required by applicable law. Access to personal information
            should be limited to authorized persons who need it for legitimate
            business or operational purposes.
        </p>

        <h2>5. Cookies and Website Data</h2>
        <p>
            Our website may use session information and, where configured,
            cookies to maintain login sessions, remember preferences, and
            support website functionality. You can manage cookies through
            your browser settings, although some website features may not
            work correctly if cookies are disabled.
        </p>

        <h2>6. Data Retention</h2>
        <p>
            Personal information may be retained for as long as necessary
            to provide website services, maintain accounts, meet legitimate
            business requirements, or comply with applicable legal obligations.
            Information should be securely deleted or anonymized when it is
            no longer required, subject to applicable law.
        </p>

        <h2>7. Your Privacy Rights</h2>
        <p>
            Subject to applicable law, you may request information about
            the personal data associated with your account, request correction
            of inaccurate information, or request deletion of your information.
            Some information may need to be retained where legally required.
        </p>

        <h2>8. Third-Party Websites</h2>
        <p>
            Our website may contain links to external websites. REKON
            Construction is not responsible for the privacy practices or
            content of third-party websites. We recommend reviewing their
            privacy policies before sharing personal information.
        </p>

        <h2>9. Children's Privacy</h2>
        <p>
            Our website is not intended to knowingly collect personal
            information from children without appropriate authorization
            where required by applicable law.
        </p>

        <h2>10. Changes to This Privacy Policy</h2>
        <p>
            We may update this Privacy Policy from time to time. Any revised
            version will be published on this page with an updated revision
            date. Please review this page periodically.
        </p>

        <h2>11. Contact Us</h2>
        <p>
            If you have questions, concerns, or requests relating to your
            personal information, please contact the REKON Construction
            website administrator through the company's official contact
            channels.
        </p>

        <a href="Register.aspx?step=3" class="back-link">
            Back to Account Details
        </a>

    </div>

</asp:Content>
