export function Scene() {
  return (
    <div className="scene" aria-hidden>
      <svg className="scene-art" viewBox="0 0 1200 800" preserveAspectRatio="xMidYMid slice">
        <defs>
          <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#3a1848" />
            <stop offset="55%" stopColor="#6a2a58" />
            <stop offset="100%" stopColor="#1a0c22" />
          </linearGradient>
          <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stopColor="#4a2458" />
            <stop offset="100%" stopColor="#120816" />
          </linearGradient>
        </defs>
        <rect width="1200" height="800" fill="url(#sky)" />
        <circle cx="920" cy="160" r="70" fill="#ffd0e4" opacity="0.55" />
        <ellipse cx="600" cy="620" rx="700" ry="180" fill="url(#water)" />
        <path d="M0 520 C 180 470, 320 560, 500 510 C 700 450, 860 540, 1200 490 L 1200 800 L 0 800 Z" fill="#241028" />
        <g fill="#120814" opacity="0.9">
          <ellipse cx="545" cy="455" rx="18" ry="18" />
          <path d="M528 478 C 530 530, 522 575, 518 610 L 572 610 C 568 560, 566 520, 562 478 Z" />
          <ellipse cx="655" cy="448" rx="17" ry="17" />
          <path d="M638 470 C 642 525, 636 575, 632 610 L 684 610 C 678 560, 676 515, 672 470 Z" />
          <path d="M560 500 C 590 530, 620 528, 648 498" stroke="#120814" strokeWidth="10" fill="none" />
        </g>
      </svg>
      <span className="bokeh" style={{ width: 120, height: 120, left: "8%", top: "18%", background: "#ff4fa3" }} />
      <span className="bokeh" style={{ width: 80, height: 80, right: "12%", top: "28%", background: "#7b5cff", animationDelay: "2s" }} />
      <span className="bokeh" style={{ width: 150, height: 150, left: "40%", bottom: "8%", background: "#ff7ab8", animationDelay: "4s" }} />
    </div>
  );
}

export function DefaultScenery() {
  return (
    <svg className="scenery" viewBox="0 0 800 480" preserveAspectRatio="xMidYMid slice" role="img" aria-label="Standart manzara">
      <defs>
        <linearGradient id="heroSky" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#5b2a62" />
          <stop offset="50%" stopColor="#c45186" />
          <stop offset="100%" stopColor="#2a1438" />
        </linearGradient>
      </defs>
      <rect width="800" height="480" fill="url(#heroSky)" />
      <circle cx="610" cy="110" r="48" fill="#ffe0ee" opacity="0.8" />
      <path d="M0 300 C 140 250, 260 340, 400 290 C 560 230, 680 320, 800 270 L 800 480 L 0 480 Z" fill="#3a1a40" />
      <path d="M0 360 C 180 320, 300 400, 480 350 C 640 310, 720 380, 800 340 L 800 480 L 0 480 Z" fill="#241028" />
      <g fill="#1a0c1c">
        <circle cx="355" cy="268" r="16" />
        <path d="M340 288 C 338 330, 332 360, 328 392 L 382 392 C 376 350, 374 320, 372 288 Z" />
        <circle cx="445" cy="262" r="15" />
        <path d="M430 282 C 434 328, 430 360, 426 392 L 478 392 C 472 350, 470 318, 466 282 Z" />
        <path d="M372 312 C 400 338, 424 336, 448 310" stroke="#1a0c1c" strokeWidth="9" fill="none" />
      </g>
    </svg>
  );
}

export function FilmArt() {
  return (
    <svg className="film-hero" viewBox="0 0 800 280" preserveAspectRatio="xMidYMid slice" aria-hidden>
      <defs>
        <linearGradient id="filmBg" x1="0" y1="0" x2="1" y2="1">
          <stop offset="0%" stopColor="#3a1848" />
          <stop offset="100%" stopColor="#1a0c22" />
        </linearGradient>
      </defs>
      <rect width="800" height="280" fill="url(#filmBg)" />
      <rect x="250" y="48" width="300" height="170" rx="16" fill="#0e0814" stroke="#ff7ab8" strokeWidth="3" />
      <rect x="268" y="66" width="264" height="120" rx="8" fill="#ff4fa3" opacity="0.35" />
      <polygon points="380,100 380,152 430,126" fill="#fff" />
      <g fill="#120814">
        <circle cx="210" cy="150" r="18" />
        <path d="M194 172 C 192 210, 188 236, 186 258 L 236 258 C 232 220, 230 196, 228 172 Z" />
        <circle cx="590" cy="150" r="18" />
        <path d="M574 172 C 572 210, 568 236, 566 258 L 616 258 C 612 220, 610 196, 608 172 Z" />
      </g>
    </svg>
  );
}
