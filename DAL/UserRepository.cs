using System;
using System.Collections.Generic;
using System.Configuration;
using System.Data;
using System.Data.SqlClient;
using UserRegistrationWebForms.Models;

namespace UserRegistrationWebForms.DAL
{
    /// <summary>
    /// Parameterized ADO.NET Data Access Layer using Stored Procedures.
    /// Prevents SQL injection and cleanly propagates SqlException for UI handling.
    /// </summary>
    public class UserRepository
    {
        private readonly string _connectionString;

        public UserRepository()
        {
            var settings = ConfigurationManager.ConnectionStrings["UserRegConnStr"];
            if (settings == null || string.IsNullOrWhiteSpace(settings.ConnectionString))
            {
                throw new ConfigurationErrorsException("Connection string 'UserRegConnStr' is missing in Web.config.");
            }
            _connectionString = settings.ConnectionString;
        }

        public List<LookupItem> GetAllStates()
        {
            var list = new List<LookupItem>();
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetAllStates", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        list.Add(new LookupItem
                        {
                            Id = Convert.ToInt32(reader["StateId"]),
                            Name = reader["StateName"].ToString()
                        });
                    }
                }
            }
            return list;
        }

        public List<LookupItem> GetAllHobbies()
        {
            var list = new List<LookupItem>();
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetAllHobbies", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        list.Add(new LookupItem
                        {
                            Id = Convert.ToInt32(reader["HobbyId"]),
                            Name = reader["HobbyName"].ToString()
                        });
                    }
                }
            }
            return list;
        }

        public List<UserModel> GetAllUsers()
        {
            var users = new List<UserModel>();
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetAllUsers", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    while (reader.Read())
                    {
                        users.Add(MapReaderToUser(reader));
                    }
                }
            }
            return users;
        }

        public UserModel GetUserById(int userId)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_GetUserById", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;
                conn.Open();
                using (SqlDataReader reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        return MapReaderToUser(reader);
                    }
                }
            }
            return null;
        }

        public int InsertUser(UserModel user)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_InsertUser", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 150).Value = user.FullName;
                cmd.Parameters.Add("@EmailId", SqlDbType.NVarChar, 150).Value = user.EmailId;
                cmd.Parameters.Add("@MobileNo", SqlDbType.VarChar, 15).Value = user.MobileNo;
                cmd.Parameters.Add("@Address", SqlDbType.NVarChar, 500).Value = user.Address;
                cmd.Parameters.Add("@Gender", SqlDbType.VarChar, 20).Value = user.Gender;
                cmd.Parameters.Add("@StateId", SqlDbType.Int).Value = user.StateId;
                cmd.Parameters.Add("@HobbyIds", SqlDbType.NVarChar, 500).Value = user.HobbyIds ?? string.Empty;

                SqlParameter outParam = new SqlParameter("@NewUserId", SqlDbType.Int)
                {
                    Direction = ParameterDirection.Output
                };
                cmd.Parameters.Add(outParam);

                conn.Open();
                cmd.ExecuteNonQuery();

                return outParam.Value != DBNull.Value ? Convert.ToInt32(outParam.Value) : 0;
            }
        }

        public void UpdateUser(UserModel user)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_UpdateUser", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = user.UserId;
                cmd.Parameters.Add("@FullName", SqlDbType.NVarChar, 150).Value = user.FullName;
                cmd.Parameters.Add("@EmailId", SqlDbType.NVarChar, 150).Value = user.EmailId;
                cmd.Parameters.Add("@MobileNo", SqlDbType.VarChar, 15).Value = user.MobileNo;
                cmd.Parameters.Add("@Address", SqlDbType.NVarChar, 500).Value = user.Address;
                cmd.Parameters.Add("@Gender", SqlDbType.VarChar, 20).Value = user.Gender;
                cmd.Parameters.Add("@StateId", SqlDbType.Int).Value = user.StateId;
                cmd.Parameters.Add("@HobbyIds", SqlDbType.NVarChar, 500).Value = user.HobbyIds ?? string.Empty;

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        public void DeleteUser(int userId)
        {
            using (SqlConnection conn = new SqlConnection(_connectionString))
            using (SqlCommand cmd = new SqlCommand("dbo.sp_DeleteUser", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.Add("@UserId", SqlDbType.Int).Value = userId;

                conn.Open();
                cmd.ExecuteNonQuery();
            }
        }

        private static UserModel MapReaderToUser(SqlDataReader reader)
        {
            return new UserModel
            {
                UserId = Convert.ToInt32(reader["UserId"]),
                FullName = reader["FullName"].ToString(),
                EmailId = reader["EmailId"].ToString(),
                MobileNo = reader["MobileNo"].ToString(),
                Address = reader["Address"].ToString(),
                Gender = reader["Gender"].ToString(),
                StateId = Convert.ToInt32(reader["StateId"]),
                StateName = reader["StateName"].ToString(),
                Hobbies = reader["Hobbies"]?.ToString() ?? string.Empty,
                HobbyIds = reader["HobbyIds"]?.ToString() ?? string.Empty,
                CreatedDate = Convert.ToDateTime(reader["CreatedDate"]),
                UpdatedDate = reader["UpdatedDate"] == DBNull.Value
                    ? (DateTime?)null
                    : Convert.ToDateTime(reader["UpdatedDate"])
            };
        }
    }
}
