'use client';

import { useState } from 'react';
import { useWriteContract, useWaitForTransactionReceipt } from 'wagmi';
import { CREDENTIALS_ADDRESS, CREDENTIALS_ABI } from '../../contracts/credentials';

/**
 * Issuer-only form to mint a new credential.
 * Visible only when the connected wallet equals the contract owner — that
 * check is done by the caller in `page.tsx`.
 */
export function IssueCredential() {
  const [studentAddress, setStudentAddress] = useState('');
  const [tokenId, setTokenId] = useState('');
  const [metadataURI, setMetadataURI] = useState('');

  const { writeContract, data: hash, isPending, error } = useWriteContract();

  const { isLoading: isConfirming, isSuccess } = useWaitForTransactionReceipt({
    hash,
  });

  function handleSubmit(e: React.FormEvent) {
    e.preventDefault();

    writeContract({
      address: CREDENTIALS_ADDRESS,
      abi: CREDENTIALS_ABI,
      functionName: 'issueCredential',
      args: [
        studentAddress as `0x${string}`,
        BigInt(tokenId),
        metadataURI,
      ],
    });
  }

  return (
    <div
      style={{
        padding: '1rem',
        border: '1px solid #ccc',
        borderRadius: '8px',
      }}
    >
      <h2>Emitir credencial (sólo issuer)</h2>

      <form onSubmit={handleSubmit}>
        <div style={{ marginBottom: '1rem' }}>
          <label>
            Address del estudiante:
            <input
              type="text"
              value={studentAddress}
              onChange={(e) => setStudentAddress(e.target.value)}
              placeholder="0x…"
              style={{ width: '100%', padding: '0.5rem', marginTop: '0.25rem' }}
            />
          </label>
        </div>

        <div style={{ marginBottom: '1rem' }}>
          <label>
            Token ID (único):
            <input
              type="number"
              value={tokenId}
              onChange={(e) => setTokenId(e.target.value)}
              placeholder="1"
              style={{ width: '100%', padding: '0.5rem', marginTop: '0.25rem' }}
            />
          </label>
        </div>

        <div style={{ marginBottom: '1rem' }}>
          <label>
            Metadata URI (IPFS):
            <input
              type="text"
              value={metadataURI}
              onChange={(e) => setMetadataURI(e.target.value)}
              placeholder="ipfs://bafy.../titulo.json"
              style={{ width: '100%', padding: '0.5rem', marginTop: '0.25rem' }}
            />
          </label>
        </div>

        <button
          type="submit"
          disabled={isPending || isConfirming}
          style={{
            padding: '0.5rem 1rem',
            cursor: isPending || isConfirming ? 'wait' : 'pointer',
          }}
        >
          {isPending
            ? 'Confirmá en la wallet…'
            : isConfirming
              ? 'Esperando confirmación…'
              : 'Emitir credencial'}
        </button>
      </form>

      {isSuccess && (
        <p style={{ color: 'green', marginTop: '1rem' }}>
          ✅ Credencial emitida. Tx:{' '}
          <a
            href={`https://sepolia.etherscan.io/tx/${hash}`}
            target="_blank"
            rel="noopener noreferrer"
          >
            {hash?.slice(0, 10)}…
          </a>
        </p>
      )}

      {error && (
        <p style={{ color: 'red', marginTop: '1rem' }}>
          Error: {error.message}
        </p>
      )}
    </div>
  );
}
