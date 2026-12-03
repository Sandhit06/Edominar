using System;

namespace UserRegistrationWebForms.Models
{
    [Serializable]
    public class UserModel
    {
        public int UserId { get; set; }
        public string FullName { get; set; }
        public string EmailId { get; set; }
        public string MobileNo { get; set; }
        public string Address { get; set; }
        public string Gender { get; set; }
        public int StateId { get; set; }
        public string StateName { get; set; }
        public string Hobbies { get; set; }
        public string HobbyIds { get; set; }
        public DateTime CreatedDate { get; set; }
        public DateTime? UpdatedDate { get; set; }
    }

    [Serializable]
    public class LookupItem
    {
        public int Id { get; set; }
        public string Name { get; set; }
    }
}
