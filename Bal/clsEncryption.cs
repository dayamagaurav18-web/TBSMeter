using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.IO;
using System.Security.Cryptography;

namespace Bal
{
    public class clsEncryption
    {
        public string EncryptionKey { get; set; }
        public string DecryptionText { get; set; }

        public string Encrypt()
        {
            return EncryptionKey;
        }

        public string Decrypt()
        {
            return DecryptionText;
        }
    }
}


