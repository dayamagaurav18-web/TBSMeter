using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Reflection;
using Dal;

namespace Bal
{
    public class clsEnergyMix
    {
        public int MixID { get; set; }

        public int PlantID { get; set; }

        public string SourceName { get; set; }

        public double PercentageValue { get; set; }

        public clsEnergyMix()
        {
            Initialization();
        }

        public void Initialization()
        {
            try
            {
                MixID = 0;

                PlantID = 0;

                SourceName = "";

                PercentageValue = 0;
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

        public clsEnergyMix(SqlDataReader reader)
        {
            try
            {
                MixID =
                    SqlDataReaderHelper.GetInt(
                        reader,
                        "MixID"
                    );

                PlantID =
                    SqlDataReaderHelper.GetInt(
                        reader,
                        "PlantID"
                    );

                SourceName =
                    SqlDataReaderHelper.GetString(
                        reader,
                        "SourceName"
                    );

                PercentageValue =
                    SqlDataReaderHelper.GetDouble(
                        reader,
                        "PercentageValue"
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

    public class clsEnergyMixCollection
    {
        public List<clsEnergyMix> lstEnergyMix = new List<clsEnergyMix>();

        public clsEnergyMixCollection(int PlantID)
        {
            lstEnergyMix = new List<clsEnergyMix>();

            try
            {
                using (SqlCommand cmd = new SqlCommand("USP_GetEnergyMix"))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    cmd.Parameters.AddWithValue("@PlantID", PlantID);

                    using (SqlDataReader reader = clsDAL.GetDataReader(cmd))
                    {
                        while (reader.Read())
                        {
                            lstEnergyMix.Add(new clsEnergyMix(reader));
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