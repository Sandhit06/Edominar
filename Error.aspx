<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="UserRegistrationWebForms.Error" %>
<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>Something Went Wrong</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="Content/site.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <div class="page-shell d-flex align-items-center justify-content-center" style="min-height: 80vh;">
            <div class="glass-card text-center" style="max-width: 520px;">
                <h2 class="fw-bold mb-2">Something went wrong</h2>
                <p class="text-secondary mb-4">
                    <asp:Label ID="lblErrorSummary" runat="server"
                        Text="An unexpected error occurred. Our system has logged the details for investigation." />
                </p>
                <a href="UserRegistration.aspx" class="btn btn-apple-primary">Return to User Registration</a>
            </div>
        </div>
    </form>
</body>
</html>
