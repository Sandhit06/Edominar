<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="UserRegistration.aspx.cs" Inherits="UserRegistrationWebForms.UserRegistration" %>

<!DOCTYPE html>
<html lang="en">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <title>User Registration & Management | ASP.NET Web Forms</title>

    <!-- Bootstrap 5 CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <!-- Select2 CSS (Auto-Complete State & Multi-Select Hobbies) -->
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    <link href="https://cdn.jsdelivr.net/npm/select2-bootstrap-5-theme@1.3.0/dist/select2-bootstrap-5-theme.min.css" rel="stylesheet" />
    <!-- Custom App CSS -->
    <link href="Content/site.css" rel="stylesheet" />
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="ScriptManager1" runat="server" EnablePageMethods="true" />

        <div class="page-shell">
            <!-- Header -->
            <div class="hero-header">
                <div>
                    <h1 class="hero-title">User Registration Portal</h1>
                    <p class="hero-subtitle">A straightforward workspace for adding, reviewing, and maintaining registration records.</p>
                </div>
                <span class="badge rounded-pill text-bg-light border px-3 py-2 text-secondary">
                    All 7 fields are mandatory
                </span>
            </div>

            <!-- Hidden field for Edit Mode UserId -->
            <asp:HiddenField ID="hfUserId" runat="server" Value="0" />

            <!-- Registration / Edit Form Card -->
            <div class="glass-card">
                <div class="section-heading">
                    <asp:Label ID="lblFormTitle" runat="server" Text="Add New User" />
                    <asp:Label ID="lblEditBadge" runat="server" CssClass="badge rounded-pill text-bg-primary" Visible="false" Text="Editing Record" />
                </div>

                <!-- Standard Web Forms ValidationSummary (ShowMessageBox="true" provides native popup fallback) -->
                <asp:ValidationSummary ID="vsUserForm" runat="server"
                    ValidationGroup="UserForm"
                    ShowMessageBox="false"
                    ShowSummary="false" />

                <div class="row g-3">
                    <!-- 1. Name -->
                    <div class="col-md-4">
                        <label for="<%= txtName.ClientID %>" class="form-label">Full Name <span class="req-star">*</span></label>
                        <asp:TextBox ID="txtName" runat="server" CssClass="form-control" MaxLength="150" placeholder="e.g. Ananya Subramanian" />
                        <asp:RequiredFieldValidator ID="rfvName" runat="server"
                            ControlToValidate="txtName"
                            ErrorMessage="Full Name is required."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                        <asp:RegularExpressionValidator ID="revName" runat="server"
                            ControlToValidate="txtName"
                            ValidationExpression="^[A-Za-z\s\.]{2,150}$"
                            ErrorMessage="Name must contain only letters, spaces, or periods (min 2 chars)."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>

                    <!-- 2. Email ID -->
                    <div class="col-md-4">
                        <label for="<%= txtEmail.ClientID %>" class="form-label">Email ID <span class="req-star">*</span></label>
                        <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" MaxLength="150" TextMode="Email" placeholder="name@example.com" />
                        <asp:RequiredFieldValidator ID="rfvEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ErrorMessage="Email ID is required."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                        <asp:RegularExpressionValidator ID="revEmail" runat="server"
                            ControlToValidate="txtEmail"
                            ValidationExpression="^[^@\s]+@[^@\s]+\.[^@\s]+$"
                            ErrorMessage="Please enter a valid Email ID (e.g., user@domain.com)."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>

                    <!-- 3. Mobile No -->
                    <div class="col-md-4">
                        <label for="<%= txtMobile.ClientID %>" class="form-label">Mobile No <span class="req-star">*</span></label>
                        <asp:TextBox ID="txtMobile" runat="server" CssClass="form-control" MaxLength="10" inputmode="numeric" autocomplete="tel"
                            placeholder="10-digit mobile number" onkeypress="return isNumericKey(event);" />
                        <asp:RequiredFieldValidator ID="rfvMobile" runat="server"
                            ControlToValidate="txtMobile"
                            ErrorMessage="Mobile No is required."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                        <asp:RegularExpressionValidator ID="revMobile" runat="server"
                            ControlToValidate="txtMobile"
                            ValidationExpression="^[6-9]\d{9}$"
                            ErrorMessage="Enter a valid 10-digit mobile number starting with 6-9."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>

                    <!-- 4. Gender (Radio Button) -->
                    <div class="col-md-4">
                        <label class="form-label d-block">Gender <span class="req-star">*</span></label>
                        <asp:RadioButtonList ID="rblGender" runat="server"
                            RepeatDirection="Horizontal" RepeatLayout="Flow" CssClass="gender-radio-list">
                            <asp:ListItem Text="Male" Value="Male" />
                            <asp:ListItem Text="Female" Value="Female" />
                            <asp:ListItem Text="Other" Value="Other" />
                        </asp:RadioButtonList>
                        <asp:RequiredFieldValidator ID="rfvGender" runat="server"
                            ControlToValidate="rblGender"
                            ErrorMessage="Please select a Gender."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>

                    <!-- 5. State (Auto-Complete Dropdown Bound from Database) -->
                    <div class="col-md-4">
                        <label for="<%= ddlState.ClientID %>" class="form-label">State (Auto-Complete) <span class="req-star">*</span></label>
                        <asp:DropDownList ID="ddlState" runat="server" CssClass="form-select select2-state" />
                        <asp:RequiredFieldValidator ID="rfvState" runat="server"
                            ControlToValidate="ddlState" InitialValue=""
                            ErrorMessage="Please select a State."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>

                    <!-- 6. Hobbies (Multi-Select Dropdown Bound from Database) -->
                    <div class="col-md-4">
                        <label for="<%= lstHobbies.ClientID %>" class="form-label">Hobbies (Multi-Select) <span class="req-star">*</span></label>
                        <asp:ListBox ID="lstHobbies" runat="server" SelectionMode="Multiple" CssClass="form-select select2-hobbies" />
                        <asp:CustomValidator ID="cvHobbies" runat="server"
                            ClientValidationFunction="validateHobbiesClient"
                            OnServerValidate="cvHobbies_ServerValidate"
                            ErrorMessage="Please select at least one Hobby."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>

                    <!-- 7. Address -->
                    <div class="col-12">
                        <label for="<%= txtAddress.ClientID %>" class="form-label">Address <span class="req-star">*</span></label>
                        <asp:TextBox ID="txtAddress" runat="server" CssClass="form-control" TextMode="MultiLine" Rows="2"
                            MaxLength="500" placeholder="House/Flat No, Street, City, PIN Code" />
                        <asp:RequiredFieldValidator ID="rfvAddress" runat="server"
                            ControlToValidate="txtAddress"
                            ErrorMessage="Address is required."
                            ValidationGroup="UserForm" Display="Dynamic" CssClass="validator-msg" />
                    </div>
                </div>

                <!-- Action Buttons -->
                <div class="d-flex gap-2 mt-4">
                    <asp:Button ID="btnSave" runat="server" Text="Save User"
                        CssClass="btn btn-apple-primary"
                        ValidationGroup="UserForm"
                        OnClientClick="return validateFormWithPopup();"
                        OnClick="btnSave_Click" />

                    <asp:Button ID="btnReset" runat="server" Text="Reset / Cancel"
                        CssClass="btn btn-apple-secondary"
                        CausesValidation="false"
                        OnClick="btnReset_Click" />
                </div>
            </div>

            <!-- Saved Users Data Grid Card -->
            <div class="glass-card">
                <div class="section-heading">
                    <span>Registered Users</span>
                    <span class="row-hint">Click any row to view full user details in a popup modal</span>
                </div>

                <div class="table-responsive">
                    <asp:GridView ID="gvUsers" runat="server"
                        AutoGenerateColumns="false"
                        DataKeyNames="UserId"
                        CssClass="grid-table"
                        GridLines="None"
                        AllowPaging="true"
                        PageSize="10"
                        OnPageIndexChanging="gvUsers_PageIndexChanging"
                        OnRowCommand="gvUsers_RowCommand"
                        OnRowDataBound="gvUsers_RowDataBound"
                        EmptyDataText="No users registered yet. Fill out the form above to add your first user.">
                        <Columns>
                            <asp:BoundField DataField="UserId" HeaderText="ID" ItemStyle-Width="60px" />
                            <asp:BoundField DataField="FullName" HeaderText="Name" />
                            <asp:BoundField DataField="EmailId" HeaderText="Email ID" />
                            <asp:BoundField DataField="MobileNo" HeaderText="Mobile No" />
                            <asp:BoundField DataField="Gender" HeaderText="Gender" />
                            <asp:BoundField DataField="StateName" HeaderText="State" />
                            <asp:TemplateField HeaderText="Hobbies">
                                <ItemTemplate>
                                    <%# FormatHobbyPills(Eval("Hobbies")?.ToString()) %>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Actions" ItemStyle-Width="150px">
                                <ItemTemplate>
                                    <asp:LinkButton ID="lnkEdit" runat="server"
                                        CommandName="EditUser"
                                        CommandArgument='<%# Eval("UserId") %>'
                                        CausesValidation="false"
                                        OnClientClick="event.stopPropagation();"
                                        CssClass="btn btn-sm btn-outline-primary rounded-pill px-3 me-1">
                                        Edit
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="lnkDelete" runat="server"
                                        CommandName="DeleteUser"
                                        CommandArgument='<%# Eval("UserId") %>'
                                        CausesValidation="false"
                                        OnClientClick="event.stopPropagation(); return confirm('Are you sure you want to delete this user record?');"
                                        CssClass="btn btn-sm btn-outline-danger rounded-pill px-3">
                                        Delete
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>

        <!-- ================================================================ -->
        <!-- POPUP MODAL 1: GRID ROW CLICK - USER DETAIL MODAL                -->
        <!-- ================================================================ -->
        <div class="modal fade" id="userDetailModal" tabindex="-1" aria-labelledby="userDetailModalLabel" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered modal-lg">
                <div class="modal-content">
                    <div class="modal-header border-0 pb-1">
                        <h5 class="modal-title fw-bold" id="userDetailModalLabel">User Profile Details</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body pt-2">
                        <div class="detail-grid">
                            <div class="detail-label">User ID</div>      <div class="detail-value" id="mdUserId"></div>
                            <div class="detail-label">Full Name</div>    <div class="detail-value" id="mdFullName"></div>
                            <div class="detail-label">Email ID</div>     <div class="detail-value" id="mdEmail"></div>
                            <div class="detail-label">Mobile No</div>    <div class="detail-value" id="mdMobile"></div>
                            <div class="detail-label">Gender</div>       <div class="detail-value" id="mdGender"></div>
                            <div class="detail-label">State</div>        <div class="detail-value" id="mdState"></div>
                            <div class="detail-label">Hobbies</div>      <div class="detail-value" id="mdHobbies"></div>
                            <div class="detail-label">Address</div>      <div class="detail-value" id="mdAddress"></div>
                            <div class="detail-label">Created On</div>   <div class="detail-value" id="mdCreated"></div>
                            <div class="detail-label">Last Updated</div> <div class="detail-value" id="mdUpdated"></div>
                        </div>
                    </div>
                    <div class="modal-footer border-0 pt-1">
                        <button type="button" class="btn btn-apple-secondary" data-bs-dismiss="modal">Close</button>
                    </div>
                </div>
            </div>
        </div>

        <!-- ================================================================ -->
        <!-- POPUP MODAL 2: VALIDATION & STATUS ALERT POPUP                   -->
        <!-- ================================================================ -->
        <div class="modal fade" id="alertPopupModal" tabindex="-1" aria-labelledby="alertPopupTitle" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content">
                    <div class="modal-header border-0 pb-1">
                        <h5 class="modal-title fw-bold" id="alertPopupTitle">Notification</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                    </div>
                    <div class="modal-body pt-2" id="alertPopupBody"></div>
                    <div class="modal-footer border-0 pt-1">
                        <button type="button" class="btn btn-apple-primary" data-bs-dismiss="modal">OK</button>
                    </div>
                </div>
            </div>
        </div>
    </form>

    <!-- Scripts: jQuery, Bootstrap 5, Select2 -->
    <script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>

    <script type="text/javascript">
        function initSelect2Controls() {
            $('.select2-state').each(function () {
                if ($(this).hasClass('select2-hidden-accessible')) return;
                $(this).select2({
                theme: 'bootstrap-5',
                placeholder: '-- Search & Select State --',
                allowClear: true,
                width: '100%'
            });
            });

            $('.select2-hobbies').each(function () {
                if ($(this).hasClass('select2-hidden-accessible')) return;
                $(this).select2({
                theme: 'bootstrap-5',
                placeholder: 'Select one or more hobbies',
                closeOnSelect: false,
                width: '100%'
            });
            });
        }

        $(document).ready(function () {
            initSelect2Controls();
        });

        // Re-initialize Select2 if wrapped in an UpdatePanel async postback
        if (typeof Sys !== 'undefined' && Sys.WebForms && Sys.WebForms.PageRequestManager) {
            Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function () {
                initSelect2Controls();
            });
        }

        // Allow only numeric digits in Mobile No
        function isNumericKey(evt) {
            var charCode = evt.which ? evt.which : evt.keyCode;
            return !(charCode > 31 && (charCode < 48 || charCode > 57));
        }

        // CustomValidator client function for Multi-Select Hobbies
        function validateHobbiesClient(sender, args) {
            var selected = $('#<%= lstHobbies.ClientID %>').val();
            args.IsValid = (selected !== null && selected.length > 0);
        }

        // Trigger ASP.NET ValidationGroup and show styled Validation Popup Modal if any field fails
        function validateFormWithPopup() {
            if (typeof Page_ClientValidate === 'function') {
                Page_ClientValidate('UserForm');
                if (!Page_IsValid) {
                    var errors = [];
                    if (typeof Page_Validators !== 'undefined') {
                        for (var i = 0; i < Page_Validators.length; i++) {
                            var v = Page_Validators[i];
                            if (v.validationGroup === 'UserForm' && !v.isvalid && v.errormessage) {
                                if (errors.indexOf(v.errormessage) === -1) {
                                    errors.push(v.errormessage);
                                }
                            }
                        }
                    }
                    var html = '<p class="mb-2 text-danger fw-semibold">Please fix the following mandatory fields:</p><ul class="mb-0">';
                    for (var j = 0; j < errors.length; j++) {
                        html += '<li>' + $('<div>').text(errors[j]).html() + '</li>';
                    }
                    html += '</ul>';
                    showPopupNotification('Validation Error', html, 'text-danger');
                    return false;
                }
            }
            return true;
        }

        // Reusable Popup Modal for Validation, Success, and Error messages
        function showPopupNotification(title, htmlMessage, titleClass) {
            var titleEl = document.getElementById('alertPopupTitle');
            titleEl.textContent = title;
            titleEl.className = 'modal-title fw-bold ' + (titleClass || '');
            document.getElementById('alertPopupBody').innerHTML = htmlMessage;
            var modal = new bootstrap.Modal(document.getElementById('alertPopupModal'));
            modal.show();
        }

        // GridView Row Click -> Show Detail Data in Modal Popup
        function showUserDetailModal(row, evt) {
            if (evt && evt.target && $(evt.target).closest('a,button,input,select').length > 0) return;
            if (evt && evt.type === 'keydown') {
                if (evt.key !== 'Enter' && evt.key !== ' ') return;
                evt.preventDefault();
            }
            if (evt && evt.target && (evt.target.tagName === 'A' || evt.target.tagName === 'BUTTON' || $(evt.target).closest('a,button').length > 0)) {
                return;
            }
            var $row = $(row);
            $('#mdUserId').text('#' + $row.data('userid'));
            $('#mdFullName').text($row.data('fullname'));
            $('#mdEmail').text($row.data('email'));
            $('#mdMobile').text($row.data('mobile'));
            $('#mdGender').text($row.data('gender'));
            $('#mdState').text($row.data('state'));
            $('#mdAddress').text($row.data('address'));
            $('#mdCreated').text($row.data('created'));
            $('#mdUpdated').text($row.data('updated') || 'Not updated yet');

            var hobbiesStr = ($row.data('hobbies') || '').toString();
            var $hobbiesContainer = $('#mdHobbies').empty();
            if (hobbiesStr.trim().length > 0) {
                hobbiesStr.split(',').forEach(function (h) {
                    $hobbiesContainer.append($('<span class="hobby-pill"></span>').text(h.trim()));
                });
            } else {
                $hobbiesContainer.text('—');
            }

            var modal = new bootstrap.Modal(document.getElementById('userDetailModal'));
            modal.show();
        }
    </script>
</body>
</html>
