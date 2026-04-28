'use client';

import { ConnectButton } from '@rainbow-me/rainbowkit';
import { useAccount, useReadContract } from 'wagmi';
import { MyCredential } from './components/MyCredential';
import { IssueCredential } from './components/IssueCredential';
import { CREDENTIALS_ADDRESS, CREDENTIALS_ABI } from '../contracts/credentials';

export default function Home() {
  const { address, isConnected } = useAccount();

  const { data: contractOwner } = useReadContract({
    address: CREDENTIALS_ADDRESS,
    abi: CREDENTIALS_ABI,
    functionName: 'owner',
  });

  const isIssuer =
    isConnected &&
    address &&
    contractOwner &&
    address.toLowerCase() === contractOwner.toLowerCase();

  return (
    <main style={{ padding: '2rem', maxWidth: '720px', margin: '0 auto' }}>
      <h1>UNQ — Credenciales académicas</h1>
      <p style={{ color: '#666' }}>
        Verificación de títulos universitarios sobre blockchain (ERC-721).
      </p>

      <div style={{ margin: '2rem 0' }}>
        <ConnectButton />
      </div>

      {isConnected && (
        <>
          <MyCredential />
          {isIssuer && <IssueCredential />}
          {!isIssuer && contractOwner && (
            <p style={{ color: '#888', fontSize: '0.85rem' }}>
              Sólo el issuer ({contractOwner.slice(0, 10)}…) puede emitir
              credenciales.
            </p>
          )}
        </>
      )}
    </main>
  );
}
