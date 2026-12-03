using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using UserRegistrationWebForms.DAL;
using UserRegistrationWebForms.Models;
using UserRegistrationWebForms.Utils;

namespace UserRegistrationWebForms
{
    public partial class UserRegistration : Page
    {
        private readonly UserRepository _repository = new UserRepository();

        private static readonly Regex EmailRegex = new Regex(@"^[^@\s]+@[^@\s]+\.[^@\s]+$", RegexOptions.Compiled);
        private static readonly Regex MobileRegex = new Regex(@"^[6-9]\d{9}$", RegexOptions.Compiled);
        private static readonly Regex NameRegex = new Regex(@"^[A-Za-z\s\.]{2,150}$", RegexOptions.Compiled);

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                if (!IsPostBack)
                {
                    BindStates();
                    BindHobbies();
                    BindUsersGrid();
                }
            }
            catch (Exception ex)
            {
                HandleException("UserRegistration.Page_Load", ex);
            }
        }

        private void BindStates()
        {
            var states = _repository.GetAllStates();
            ddlState.DataSource = states;
            ddlState.DataTextField = "Name";
            ddlState.DataValueField = "Id";
            ddlState.DataBind();
            ddlState.Items.Insert(0, new ListItem("-- Search & Select State --", ""));
        }

        private void BindHobbies()
        {
            var hobbies = _repository.GetAllHobbies();
            lstHobbies.DataSource = hobbies;
            lstHobbies.DataTextField = "Name";
            lstHobbies.DataValueField = "Id";
            lstHobbies.DataBind();
        }

        private void BindUsersGrid()
        {
            var users = _repository.GetAllUsers();
            gvUsers.DataSource = users;
            gvUsers.DataBind();
        }

        protected void cvHobbies_ServerValidate(object source, ServerValidateEventArgs args)
        {
            args.IsValid = lstHobbies.Items.Cast<ListItem>().Any(i => i.Selected);
        }

        protected void btnSave_Click(object sender, EventArgs e)
        {
            try
            {
                // Server-side validation mirror (cannot be bypassed by disabling JavaScript)
                Page.Validate("UserForm");
                var validationErrors = ValidateServerInputs();

                if (!Page.IsValid || validationErrors.Count > 0)
                {
                    var sb = new StringBuilder("<p class='mb-2 text-danger fw-semibold'>Please fix the following errors:</p><ul class='mb-0'>");
                    foreach (string err in validationErrors)
                    {
                        sb.AppendFormat("<li>{0}</li>", HttpUtility.HtmlEncode(err));
                    }
                    sb.Append("</ul>");
                    ShowPopup("Validation Error", sb.ToString(), "text-danger");
                    return;
                }

                string selectedHobbyIds = string.Join(",",
                    lstHobbies.Items.Cast<ListItem>()
                        .Where(i => i.Selected)
                        .Select(i => i.Value));

                int editUserId = int.TryParse(hfUserId.Value, out int parsedId) ? parsedId : 0;

                var model = new UserModel
                {
                    UserId = editUserId,
                    FullName = txtName.Text.Trim(),
                    EmailId = txtEmail.Text.Trim().ToLowerInvariant(),
                    MobileNo = txtMobile.Text.Trim(),
                    Address = txtAddress.Text.Trim(),
                    Gender = rblGender.SelectedValue,
                    StateId = Convert.ToInt32(ddlState.SelectedValue),
                    HobbyIds = selectedHobbyIds
                };

                if (editUserId == 0)
                {
                    int newId = _repository.InsertUser(model);
                    ResetForm();
                    BindUsersGrid();
                    ShowPopup("Success", $"User <strong>{HttpUtility.HtmlEncode(model.FullName)}</strong> saved successfully (ID: #{newId}).", "text-success");
                }
                else
                {
                    _repository.UpdateUser(model);
                    ResetForm();
                    BindUsersGrid();
                    ShowPopup("Updated", $"User <strong>{HttpUtility.HtmlEncode(model.FullName)}</strong> updated successfully.", "text-success");
                }
            }
            catch (SqlException sqlEx)
            {
                HandleSqlException("UserRegistration.btnSave_Click", sqlEx);
            }
            catch (Exception ex)
            {
                HandleException("UserRegistration.btnSave_Click", ex);
            }
        }

        protected void btnReset_Click(object sender, EventArgs e)
        {
            ResetForm();
        }

        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            try
            {
                if (!int.TryParse(e.CommandArgument?.ToString(), out int userId))
                    return;

                if (e.CommandName == "EditUser")
                {
                    LoadUserForEdit(userId);
                }
                else if (e.CommandName == "DeleteUser")
                {
                    _repository.DeleteUser(userId);
                    if (hfUserId.Value == userId.ToString())
                    {
                        ResetForm();
                    }
                    BindUsersGrid();
                    ShowPopup("Deleted", $"User record #{userId} has been deleted.", "text-success");
                }
            }
            catch (SqlException sqlEx)
            {
                HandleSqlException("UserRegistration.gvUsers_RowCommand", sqlEx);
            }
            catch (Exception ex)
            {
                HandleException("UserRegistration.gvUsers_RowCommand", ex);
            }
        }

        protected void gvUsers_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            try
            {
                gvUsers.PageIndex = e.NewPageIndex;
                BindUsersGrid();
            }
            catch (Exception ex)
            {
                HandleException("UserRegistration.gvUsers_PageIndexChanging", ex);
            }
        }

        protected void gvUsers_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType == DataControlRowType.DataRow && e.Row.DataItem is UserModel user)
            {
                e.Row.CssClass = "clickable-row";
                e.Row.Attributes["tabindex"] = "0";
                e.Row.Attributes["aria-label"] = "View details for " + user.FullName;
                e.Row.Attributes["data-userid"] = user.UserId.ToString();
                e.Row.Attributes["data-fullname"] = user.FullName;
                e.Row.Attributes["data-email"] = user.EmailId;
                e.Row.Attributes["data-mobile"] = user.MobileNo;
                e.Row.Attributes["data-address"] = user.Address;
                e.Row.Attributes["data-gender"] = user.Gender;
                e.Row.Attributes["data-state"] = user.StateName;
                e.Row.Attributes["data-hobbies"] = user.Hobbies;
                e.Row.Attributes["data-created"] = user.CreatedDate.ToString("dd MMM yyyy, hh:mm tt");
                e.Row.Attributes["data-updated"] = user.UpdatedDate.HasValue
                    ? user.UpdatedDate.Value.ToString("dd MMM yyyy, hh:mm tt")
                    : string.Empty;
                e.Row.Attributes["onclick"] = "showUserDetailModal(this, event);";
                e.Row.Attributes["onkeydown"] = "showUserDetailModal(this, event);";
                e.Row.ToolTip = "Click to view full details";
            }
        }

        protected string FormatHobbyPills(string hobbiesCsv)
        {
            if (string.IsNullOrWhiteSpace(hobbiesCsv)) return "—";
            var sb = new StringBuilder();
            foreach (string h in hobbiesCsv.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
            {
                sb.AppendFormat("<span class='hobby-pill'>{0}</span>", HttpUtility.HtmlEncode(h.Trim()));
            }
            return sb.ToString();
        }

        private void LoadUserForEdit(int userId)
        {
            var user = _repository.GetUserById(userId);
            if (user == null)
            {
                ShowPopup("Not Found", "The selected user record no longer exists.", "text-warning");
                BindUsersGrid();
                return;
            }

            hfUserId.Value = user.UserId.ToString();
            txtName.Text = user.FullName;
            txtEmail.Text = user.EmailId;
            txtMobile.Text = user.MobileNo;
            txtAddress.Text = user.Address;

            rblGender.ClearSelection();
            var genderItem = rblGender.Items.FindByValue(user.Gender);
            if (genderItem != null) genderItem.Selected = true;

            ddlState.ClearSelection();
            var stateItem = ddlState.Items.FindByValue(user.StateId.ToString());
            if (stateItem != null) stateItem.Selected = true;

            lstHobbies.ClearSelection();
            if (!string.IsNullOrWhiteSpace(user.HobbyIds))
            {
                var ids = new HashSet<string>(user.HobbyIds.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries));
                foreach (ListItem item in lstHobbies.Items)
                {
                    if (ids.Contains(item.Value)) item.Selected = true;
                }
            }

            lblFormTitle.Text = $"Edit User (#{user.UserId})";
            lblEditBadge.Visible = true;
            btnSave.Text = "Update User";
        }

        private void ResetForm()
        {
            hfUserId.Value = "0";
            txtName.Text = string.Empty;
            txtEmail.Text = string.Empty;
            txtMobile.Text = string.Empty;
            txtAddress.Text = string.Empty;
            rblGender.ClearSelection();
            ddlState.ClearSelection();
            if (ddlState.Items.Count > 0) ddlState.SelectedIndex = 0;
            lstHobbies.ClearSelection();

            lblFormTitle.Text = "Add New User";
            lblEditBadge.Visible = false;
            btnSave.Text = "Save User";
        }

        private List<string> ValidateServerInputs()
        {
            var errors = new List<string>();
            if (string.IsNullOrWhiteSpace(txtName.Text))
                errors.Add("Full Name is required.");
            else if (!NameRegex.IsMatch(txtName.Text.Trim()))
                errors.Add("Name must contain only letters, spaces, or periods (min 2 chars).");

            if (string.IsNullOrWhiteSpace(txtEmail.Text))
                errors.Add("Email ID is required.");
            else if (!EmailRegex.IsMatch(txtEmail.Text.Trim()))
                errors.Add("Please enter a valid Email ID.");

            if (string.IsNullOrWhiteSpace(txtMobile.Text))
                errors.Add("Mobile No is required.");
            else if (!MobileRegex.IsMatch(txtMobile.Text.Trim()))
                errors.Add("Enter a valid 10-digit mobile number starting with 6-9.");

            if (string.IsNullOrWhiteSpace(txtAddress.Text))
                errors.Add("Address is required.");

            if (string.IsNullOrEmpty(rblGender.SelectedValue))
                errors.Add("Please select a Gender.");

            if (string.IsNullOrEmpty(ddlState.SelectedValue))
                errors.Add("Please select a State.");

            if (!lstHobbies.Items.Cast<ListItem>().Any(i => i.Selected))
                errors.Add("Please select at least one Hobby.");

            return errors;
        }

        private void HandleSqlException(string source, SqlException sqlEx)
        {
            ErrorLogger.LogException(source, sqlEx);

            // SQL Server unique constraint violation codes: 2627 (PK/UQ), 2601 (Unique Index)
            if (sqlEx.Number == 2627 || sqlEx.Number == 2601)
            {
                string msg = sqlEx.Message.Contains("UQ_Users_EmailId")
                    ? "This Email ID is already registered. Please use a different email address."
                    : sqlEx.Message.Contains("UQ_Users_MobileNo")
                        ? "This Mobile No is already registered. Please use a different mobile number."
                        : "A record with the same unique Email ID or Mobile No already exists.";
                ShowPopup("Duplicate Entry", HttpUtility.HtmlEncode(msg), "text-danger");
            }
            else
            {
                ShowPopup("Database Error", "Unable to complete the database operation right now. The error has been logged.", "text-danger");
            }
        }

        private void HandleException(string source, Exception ex)
        {
            ErrorLogger.LogException(source, ex);
            ShowPopup("Unexpected Error", "Something went wrong while processing your request. The issue has been logged for review.", "text-danger");
        }

        private void ShowPopup(string title, string htmlMessage, string titleCssClass)
        {
            string safeTitle = HttpUtility.JavaScriptStringEncode(title);
            string safeBody = HttpUtility.JavaScriptStringEncode(htmlMessage);
            string safeClass = HttpUtility.JavaScriptStringEncode(titleCssClass ?? string.Empty);

            string script = $"$(function(){{ showPopupNotification('{safeTitle}', '{safeBody}', '{safeClass}'); }});";
            ScriptManager.RegisterStartupScript(this, GetType(), Guid.NewGuid().ToString(), script, true);
        }
    }
}
