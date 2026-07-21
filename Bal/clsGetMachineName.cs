using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsGetMachineName
    {
        public int MachineID { get; set; }
        public string MachineName { get; set; }

        public clsGetMachineName()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                MachineID = 0;
                MachineName = "";

            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError
                    );

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }

        public clsGetMachineName(SqlDataReader reader)
        {
            try
            {
                MachineID = SqlDataReaderHelper.GetInt( reader,
                        "MachineID"
                    );

                MachineName =
                    SqlDataReaderHelper.GetString(
                        reader,
                        "MachineName"
                    );
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError
                    );

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }
    }

    public class clsGetMachineNameCollection
    {
        public List<clsGetMachineName> lstMachineName = new List<clsGetMachineName>();

        public clsGetMachineNameCollection()
        {
            lstMachineName = new List<clsGetMachineName>();
            try
            {
                using (SqlCommand cmd = new SqlCommand("sp_GetMachineName"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstMachineName.Add(new clsGetMachineName(reader));
                        }
                    }
                }
            }
            catch (clsException objEx)
            {
                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
            catch (Exception ex)
            {
                clsException objEx =
                    new clsException(
                        ex,
                        TypeOfError.ApplicationError
                    );

                objEx.ErrorPath += "\\" +
                    MethodBase.GetCurrentMethod()
                    .DeclaringType.Name + "." +
                    MethodBase.GetCurrentMethod().Name + "()";

                throw objEx;
            }
        }
    }
}