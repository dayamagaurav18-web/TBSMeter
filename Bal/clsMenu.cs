using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using System.Configuration;
using System.Data.SqlClient;
using System.Data.SqlTypes;
using Dal;
using System.Reflection;

namespace Bal
{
    public class clsMenu
    {
        public int    MenuID = 0;
        public string MenuTitle = "";
        public string MenuIcon = "";
        public string MenuUrl = "";
        public string MenuSection = "";
        public int    DisplayOrder = 0;

        public clsMenu()
        {
            Initialization();
        }

        public void Initialization() //initialization  
        {
            try
            {
                MenuID = 0;
                MenuTitle = "";
                MenuIcon = "";
                MenuUrl = "";
                MenuSection = "";
                DisplayOrder = 0;
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }

        public clsMenu(SqlDataReader reader)
        {
            try
            {

                MenuID = SqlDataReaderHelper.GetInt(reader, "MenuID");
                MenuTitle = SqlDataReaderHelper.GetString(reader, "MenuTitle");
                MenuIcon = SqlDataReaderHelper.GetString(reader, "MenuIcon");
                MenuUrl = SqlDataReaderHelper.GetString(reader, "MenuUrl");
                MenuSection = SqlDataReaderHelper.GetString(reader, "MenuSection");
                DisplayOrder = SqlDataReaderHelper.GetInt(reader, "DisplayOrder");

            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }
    }

    public class clsUserTypeIdWiseMenuCollection
    {
        public List<clsMenu> lstUserTypeIdWiseMenu = new List<clsMenu>();
        public clsUserTypeIdWiseMenuCollection(int UserTypeID)
        {
            lstUserTypeIdWiseMenu = new System.Collections.Generic.List<clsMenu>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("USP_GetMenuByUserTypeID"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@UserTypeID", UserTypeID);
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstUserTypeIdWiseMenu.Add(new clsMenu(reader));
                        }
                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
            catch (Exception ex)
            {
                clsException objEx = new clsException(ex, TypeOfError.ApplicationError);
                objEx.ErrorPath += "\\" + MethodBase.GetCurrentMethod().DeclaringType.Name + "." + MethodBase.GetCurrentMethod().Name + "()";
                throw objEx;  //ErrorLog.LogErrorMessage(objEx);
            }
        }
    }

}