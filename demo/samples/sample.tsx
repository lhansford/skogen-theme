import { useState } from "react";

type Props = { label: string; count?: number };

export function Swatch({ label, count = 0 }: Props) {
  const [active, setActive] = useState(false);
  return (
    <div className="swatch" onClick={() => setActive(!active)}>
      <span>{label}</span>
      {active && <strong>{count}</strong>}
    </div>
  );
}
