
using System;
using System.Security.Cryptography;
using System.Text;

namespace MyApplication01.Classes
{
    public static class PasswordHelper
    {
        private const int SaltSize = 16;
        private const int HashSize = 32;
        private const int Iterations = 210000;

        public static void CreatePasswordHash(
            string password,
            out byte[] passwordHash,
            out byte[] passwordSalt)
        {
            passwordSalt = new byte[SaltSize];

            using (RandomNumberGenerator rng =
                RandomNumberGenerator.Create())
            {
                rng.GetBytes(passwordSalt);
            }

            passwordHash = PBKDF2_SHA256(
                password, passwordSalt, Iterations);
        }

        public static bool VerifyPassword(
            string password,
            byte[] storedHash,
            byte[] storedSalt)
        {
            if (storedHash == null || storedSalt == null ||
                storedHash.Length != HashSize ||
                storedSalt.Length != SaltSize)
            {
                return false;
            }

            byte[] newHash = PBKDF2_SHA256(
                password, storedSalt, Iterations);

            return AreEqual(storedHash, newHash);
        }

        private static byte[] PBKDF2_SHA256(
            string password,
            byte[] salt,
            int iterations)
        {
            byte[] passwordBytes = Encoding.UTF8.GetBytes(password);

            // First PBKDF2 block: salt + block index 1.
            byte[] block = new byte[salt.Length + 4];
            Buffer.BlockCopy(salt, 0, block, 0, salt.Length);

            block[block.Length - 1] = 1;

            byte[] result = new byte[HashSize];
            byte[] current;

            using (HMACSHA256 hmac = new HMACSHA256(passwordBytes))
            {
                current = hmac.ComputeHash(block);

                Buffer.BlockCopy(
                    current, 0, result, 0, HashSize);

                for (int i = 1; i < iterations; i++)
                {
                    current = hmac.ComputeHash(current);

                    for (int j = 0; j < HashSize; j++)
                    {
                        result[j] ^= current[j];
                    }
                }
            }

            return result;
        }

        private static bool AreEqual(byte[] a, byte[] b)
        {
            if (a == null || b == null || a.Length != b.Length)
                return false;

            int result = 0;

            for (int i = 0; i < a.Length; i++)
            {
                result |= a[i] ^ b[i];
            }

            return result == 0;
        }
    }
}
