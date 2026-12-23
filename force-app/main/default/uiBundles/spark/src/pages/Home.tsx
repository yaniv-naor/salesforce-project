import { useState } from 'react';

export default function Home() {
  const [inverted, setInverted] = useState(false);

  return (
    <div
      className="min-h-screen flex flex-col items-center justify-center"
      style={{
        backgroundColor: inverted ? '#000000' : '#ffffff',
        color: inverted ? '#ffffff' : '#000000',
      }}
    >
      <h1 className="text-4xl font-bold mb-8">React Internal App</h1>
      <button
        onClick={() => setInverted(!inverted)}
        className="px-6 py-2 rounded border-2 font-semibold cursor-pointer"
        style={{
          borderColor: inverted ? '#ffffff' : '#000000',
          backgroundColor: 'transparent',
          color: 'inherit',
        }}
      >
        Toggle Colors
      </button>
    </div>
  );
}
