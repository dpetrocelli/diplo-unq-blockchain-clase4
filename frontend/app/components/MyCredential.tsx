'use client';

import { useAccount, useReadContract } from 'wagmi';
import { CREDENTIALS_ADDRESS, CREDENTIALS_ABI } from '../../contracts/credentials';

/**
 * Shows the connected wallet's credential balance and (if any) the metadata of
 * tokenId = 1. For the final project the students extend this to enumerate
 * every credential the user owns (e.g. by listening to CredentialIssued events).
 */
export function MyCredential() {
  const { address } = useAccount();

  const { data: balance, isLoading: loadingBalance } = useReadContract({
    address: CREDENTIALS_ADDRESS,
    abi: CREDENTIALS_ABI,
    functionName: 'balanceOf',
    args: address ? [address] : undefined,
  });

  // Demo: read tokenURI for tokenId 1. In the final project this becomes a
  // dynamic list of every tokenId the wallet owns.
  const { data: tokenURI } = useReadContract({
    address: CREDENTIALS_ADDRESS,
    abi: CREDENTIALS_ABI,
    functionName: 'tokenURI',
    args: [1n],
  });

  const { data: isValid } = useReadContract({
    address: CREDENTIALS_ADDRESS,
    abi: CREDENTIALS_ABI,
    functionName: 'isValid',
    args: [1n],
  });

  if (loadingBalance) {
    return <p>Cargando credenciales…</p>;
  }

  return (
    <div
      style={{
        padding: '1rem',
        border: '1px solid #ccc',
        borderRadius: '8px',
        marginBottom: '1rem',
      }}
    >
      <h2>Mis credenciales</h2>
      <p style={{ fontSize: '1.5rem', fontWeight: 'bold' }}>
        {balance?.toString() ?? '0'} título(s) UNQ
      </p>

      <hr style={{ margin: '1rem 0' }} />

      <h3>Verificar credencial #1</h3>
      <p>
        <strong>Válida:</strong>{' '}
        {isValid === undefined ? '…' : isValid ? '✅ sí' : '❌ no'}
      </p>
      {tokenURI && (
        <p style={{ fontSize: '0.85rem', wordBreak: 'break-all' }}>
          <strong>Metadata:</strong>{' '}
          <a
            href={
              tokenURI.startsWith('ipfs://')
                ? `https://ipfs.io/ipfs/${tokenURI.replace('ipfs://', '')}`
                : tokenURI
            }
            target="_blank"
            rel="noopener noreferrer"
          >
            {tokenURI}
          </a>
        </p>
      )}
    </div>
  );
}
