"use client";
/* eslint-disable @next/next/no-img-element */



import { FormEvent, useCallback, useEffect, useMemo, useRef, useState } from "react";
import {
  api,
  daysTogether,
  firstName,
  formatUzDate,
  initials,
  mediaUrl,
  youtubeEmbed,
} from "@/lib/client";
import type { Comment, Couple, MemoryCard, RoomState, Tab, Theme, User } from "@/lib/types";
import { DefaultScenery, FilmArt, Scene } from "./Scene";

const EMOJIS = ["♡", "😍", "🥰", "😊", "😔", "✨", "🌸", "💌"];

function Icon({ name }: { name: "share" | "camera" | "home" | "heart" | "film" | "user" | "send" }) {
  const paths: Record<typeof name, string> = {
    share: "M4 12v7a1 1 0 0 0 1 1h14a1 1 0 0 0 1-1v-7M16 6l-4-4-4 4M12 2v14",
    camera: "M4 8h3l2-2h6l2 2h3v11H4V8zm8 3.5A3.5 3.5 0 1 0 12 18a3.5 3.5 0 0 0 0-6.5z",
    home: "M4 11.5 12 4l8 7.5V20a1 1 0 0 1-1 1h-5v-6H10v6H5a1 1 0 0 1-1-1v-8.5z",
    heart: "M12 20s-7-4.4-7-9.2A3.8 3.8 0 0 1 12 8a3.8 3.8 0 0 1 7 2.8C19 15.6 12 20 12 20z",
    film: "M4 6h16v12H4V6zm3 0v12m10-12v12M4 10h3m10 0h3M4 14h3m10 0h3",
    user: "M12 12a4 4 0 1 0-4-4 4 4 0 0 0 4 4zm-7 8a7 7 0 0 1 14 0",
    send: "M4 12 20 4l-6 16-2-6-6-2z",
  };
  return (
    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" strokeLinecap="round" strokeLinejoin="round" aria-hidden>
      <path d={paths[name]} />
    </svg>
  );
}

type MeResponse = { user: User | null; couple: Couple | null };

export function LoveStoryApp() {
  const [booting, setBooting] = useState(true);
  const [user, setUser] = useState<User | null>(null);
  const [couple, setCouple] = useState<Couple | null>(null);
  const [tab, setTab] = useState<Tab>("home");
  const [theme, setTheme] = useState<Theme>("dark");

  const applyTheme = useCallback((next: Theme) => {
    setTheme(next);
    document.documentElement.dataset.theme = next;
    localStorage.setItem("lovestory-theme", next);
  }, []);

  const refresh = useCallback(async () => {
    const data = await api<MeResponse>("/api/auth/me");
    setUser(data.user);
    setCouple(data.couple);
    if (data.user?.theme) applyTheme(data.user.theme);
    return data;
  }, [applyTheme]);

  useEffect(() => {
    const saved = localStorage.getItem("lovestory-theme");
    if (saved === "light" || saved === "dark") applyTheme(saved);
    refresh()
      .catch(() => undefined)
      .finally(() => setBooting(false));
  }, [applyTheme, refresh]);

  if (booting) {
    return (
      <div className="app-shell">
        <Scene />
        <div className="frame">
          <p className="lead">LoveStory yuklanmoqda...</p>
        </div>
      </div>
    );
  }

  return (
    <div className="app-shell">
      <Scene />
      <div className="frame">
        {!user ? (
          <AuthScreen onDone={refresh} />
        ) : !couple ? (
          <CoupleSetup user={user} onDone={refresh} onLogout={async () => {
            await api("/api/auth/logout", { method: "POST" });
            setUser(null);
            setCouple(null);
          }} />
        ) : (
          <>
            {tab === "home" && <HomeScreen user={user} couple={couple} onRefresh={refresh} />}
            {tab === "memories" && <MemoriesScreen />}
            {tab === "film" && <FilmScreen />}
            {tab === "profile" && (
              <ProfileScreen
                user={user}
                theme={theme}
                onTheme={async (next) => {
                  applyTheme(next);
                  await api("/api/profile", { method: "PATCH", body: JSON.stringify({ theme: next }) });
                  await refresh();
                }}
                onRefresh={refresh}
                onLogout={async () => {
                  await api("/api/auth/logout", { method: "POST" });
                  setUser(null);
                  setCouple(null);
                  setTab("home");
                }}
              />
            )}
            <nav className="nav">
              {(
                [
                  ["home", "Asosiy", "home"],
                  ["memories", "Xotiralar", "heart"],
                  ["film", "Film Room", "film"],
                  ["profile", "Profil", "user"],
                ] as const
              ).map(([id, label, icon]) => (
                <button key={id} className={tab === id ? "active" : ""} onClick={() => setTab(id)}>
                  <Icon name={icon} />
                  {label}
                </button>
              ))}
            </nav>
          </>
        )}
      </div>
    </div>
  );
}

function AuthScreen({ onDone }: { onDone: () => Promise<unknown> }) {
  const [mode, setMode] = useState<"login" | "register">("login");
  const [show, setShow] = useState(false);
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  async function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    setBusy(true);
    const form = new FormData(event.currentTarget);
    try {
      if (mode === "login") {
        await api("/api/auth/login", {
          method: "POST",
          body: JSON.stringify({ login: form.get("login"), password: form.get("password") }),
        });
      } else {
        await api("/api/auth/register", {
          method: "POST",
          body: JSON.stringify({
            fullName: form.get("fullName"),
            username: form.get("username"),
            email: form.get("email"),
            password: form.get("password"),
          }),
        });
      }
      await onDone();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Xatolik");
    } finally {
      setBusy(false);
    }
  }

  return (
    <div>
      <p className="eyebrow">WELCOME TO LOVESTORY</p>
      <h1 className="h1 serif">Bu hikoya sizniki.</h1>
      <p className="lead">Kirish yoki yangi hisob yaratish orqali boshlang.</p>
      <div className="card auth-card">
        <div className="tabs">
          <button className={mode === "login" ? "active" : ""} onClick={() => setMode("login")}>Kirish</button>
          <button className={mode === "register" ? "active" : ""} onClick={() => setMode("register")}>Ro&apos;yxatdan o&apos;tish</button>
        </div>
        <form onSubmit={onSubmit}>
          {mode === "register" && (
            <>
              <label className="field"><span>To&apos;liq ismingiz</span><input name="fullName" placeholder="Fazliddin Aminov" required /></label>
              <label className="field"><span>Username</span><input name="username" placeholder="fazliddin" required /></label>
              <label className="field"><span>Email manzil</span><input name="email" type="email" placeholder="siz@email.com" required /></label>
            </>
          )}
          {mode === "login" && (
            <label className="field"><span>Username yoki email</span><input name="login" required /></label>
          )}
          <label className="field">
            <span>Parol</span>
            <div className="password-wrap">
              <input name="password" type={show ? "text" : "password"} placeholder="Kamida 6 ta belgi" minLength={6} required />
              <button type="button" aria-label={show ? "Parolni yashirish" : "Parolni ko'rsatish"} onClick={() => setShow((v) => !v)}>{show ? "🙈" : "👁"}</button>
            </div>
          </label>
          {error && <p className="error">{error}</p>}
          <button className="btn btn-pink btn-block" disabled={busy}>
            {mode === "login" ? "Kirish ♡" : "Hisob yaratish ♡"}
          </button>
        </form>
      </div>
    </div>
  );
}

function CoupleSetup({
  user,
  onDone,
  onLogout,
}: {
  user: User;
  onDone: () => Promise<unknown>;
  onLogout: () => Promise<void>;
}) {
  const [mode, setMode] = useState<"create" | "join">("create");
  const [error, setError] = useState("");
  const [invite, setInvite] = useState("");

  async function create(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    const form = new FormData(event.currentTarget);
    try {
      const data = await api<{ inviteCode: string }>("/api/couple/create", {
        method: "POST",
        body: JSON.stringify({
          nameA: form.get("nameA"),
          nameB: form.get("nameB"),
          startDate: form.get("startDate"),
        }),
      });
      setInvite(data.inviteCode);
      await onDone();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Xatolik");
    }
  }

  async function join(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setError("");
    const form = new FormData(event.currentTarget);
    try {
      await api("/api/couple/join", {
        method: "POST",
        body: JSON.stringify({ inviteCode: form.get("inviteCode") }),
      });
      await onDone();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Xatolik");
    }
  }

  return (
    <div>
      <p className="eyebrow">LOVESTORY</p>
      <h1 className="h1 serif">Salom, {firstName(user.fullName)}!</h1>
      <p className="lead">Juftlikni yarating yoki taklif kodi bilan qo&apos;shiling.</p>
      <div className="card auth-card">
        <div className="tabs">
          <button className={mode === "create" ? "active" : ""} onClick={() => setMode("create")}>Yaratish</button>
          <button className={mode === "join" ? "active" : ""} onClick={() => setMode("join")}>Qo&apos;shilish</button>
        </div>
        {mode === "create" ? (
          <form onSubmit={create}>
            <label className="field"><span>Sizning ismingiz</span><input name="nameA" defaultValue={firstName(user.fullName)} required /></label>
            <label className="field"><span>Juftingiz ismi</span><input name="nameB" required /></label>
            <label className="field"><span>Birgalikdagi sana</span><input name="startDate" type="date" required /></label>
            {error && <p className="error">{error}</p>}
            <button className="btn btn-pink btn-block">Juftlik yaratish ♡</button>
          </form>
        ) : (
          <form onSubmit={join}>
            <label className="field"><span>Taklif kodi</span><input name="inviteCode" placeholder="ABC123" required /></label>
            {error && <p className="error">{error}</p>}
            <button className="btn btn-pink btn-block">Qo&apos;shilish ♡</button>
          </form>
        )}
        {invite && <p className="ok">Taklif kodi: {invite}</p>}
        <button className="btn btn-ghost btn-block" style={{ marginTop: 12 }} onClick={() => void onLogout()}>Chiqish</button>
      </div>
    </div>
  );
}

function Avatar({ name, mediaId }: { name: string; mediaId?: string | null }) {
  const src = mediaUrl(mediaId);
  return (
    <div className="avatar">
      {src ? <img src={src} alt={name} /> : initials(name)}
    </div>
  );
}

function HomeScreen({
  user,
  couple,
  onRefresh,
}: {
  user: User;
  couple: Couple;
  onRefresh: () => Promise<unknown>;
}) {
  const [share, setShare] = useState(false);
  const [photo, setPhoto] = useState(false);
  const [how, setHow] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);
  const days = daysTogether(couple.startDate);
  const photoSrc = mediaUrl(couple.photoMediaId);
  const me = couple.members.find((m) => m.id === user.id) ?? couple.members[0];
  const partner = couple.members.find((m) => m.id !== user.id);

  async function changePhoto(file: File) {
    const form = new FormData();
    form.set("file", file);
    await api("/api/couple/photo", { method: "POST", body: form });
    await onRefresh();
    setPhoto(false);
  }

  return (
    <div>
      <div className="topbar">
        <div className="brand"><span className="heart">♥</span> LoveStory <span className="heart">♥</span></div>
      </div>
      <h1 className="h1 serif">Salom, {firstName(user.fullName)}! ♡</h1>
      <p className="lead">🔒 Faqat sizlar uchun</p>
      <section className="card hero">
        <div className="avatars">
          <Avatar name={couple.nameA} mediaId={me?.avatarMediaId} />
          <div className="join-heart">♥</div>
          <Avatar name={couple.nameB} mediaId={partner?.avatarMediaId} />
        </div>
        <p className="couple-names script">{couple.nameA} & {couple.nameB}</p>
        <div className="hero-photo">
          {photoSrc ? <img src={photoSrc} alt="Juftlik surati" /> : <DefaultScenery />}
          <button className="icon-btn left" onClick={() => setShare(true)} aria-label="Ulashish"><Icon name="share" /></button>
          <button className="icon-btn right" onClick={() => setPhoto(true)} aria-label="Surat"><Icon name="camera" /></button>
        </div>
        <div className="day-count">
          <strong>{days}</strong>
          <div>kundan beri birgasiz</div>
          <span>Birgalikdagi sana: {formatUzDate(couple.startDate)}</span>
        </div>
      </section>
      {couple.memberCount < 2 && (
        <div className="invite">
          <span>Juftingiz uchun kod: <b>{couple.inviteCode}</b></span>
          <button className="btn btn-ghost" onClick={() => navigator.clipboard.writeText(couple.inviteCode)}>Nusxa</button>
        </div>
      )}
      <section className="card story-block">
        <h2 className="serif">Bizning hikoyamiz</h2>
        <p>Avvalgi xotiralarimiz shu yerda saqlanadi.</p>
      </section>
      <section className="card story-block">
        <p className="eyebrow">LOVESTORY</p>
        <h2 className="serif">Ikkingiz uchun bir makon</h2>
        <p>Kunlaringiz, suratlaringiz va birga tomosha qiladigan kinolaringiz shu yerda, faqat ikkalangiz uchun.</p>
        <button className="how" onClick={() => setHow((v) => !v)}>
          Qanday foydalaniladi? <span>{how ? "▴" : "▾"}</span>
        </button>
        {how && (
          <div className="how-body">
            Xotira qo&apos;shing, Film Roomda xona oching va juftingizni kod bilan taklif qiling. Profil orqali ism, mavzu va parolni yangilang.
          </div>
        )}
      </section>
      {share && (
        <ShareSheet
          title="Ulashish"
          onClose={() => setShare(false)}
          text={`${couple.nameA} & ${couple.nameB} — ${days} kundan beri birgamiz ♡`}
          preview={
            <div className="preview-card">
              <p className="script" style={{ fontSize: 32, margin: 0 }}>{couple.nameA} & {couple.nameB}</p>
              <p style={{ fontSize: 42, margin: "8px 0" }}>{days}</p>
              <p>kundan beri birgasiz</p>
            </div>
          }
        />
      )}
      {photo && (
        <div className="sheet-backdrop" onClick={() => setPhoto(false)}>
          <div className="sheet" onClick={(e) => e.stopPropagation()}>
            <h3>Juftlik surati</h3>
            <button className="btn btn-pink btn-block" onClick={() => fileRef.current?.click()}>Juftlik suratini almashtirish</button>
            <p className="muted" style={{ textAlign: "center" }}>Bu karta ikkalangizda ham yangilanadi.</p>
            <button
              className="btn btn-ghost btn-block"
              onClick={async () => {
                await api("/api/couple/photo", { method: "DELETE" });
                await onRefresh();
                setPhoto(false);
              }}
            >
              Standart manzarani qaytarish
            </button>
            <input
              ref={fileRef}
              type="file"
              accept="image/*"
              hidden
              onChange={(e) => {
                const file = e.target.files?.[0];
                if (file) void changePhoto(file);
              }}
            />
          </div>
        </div>
      )}
    </div>
  );
}

function ShareSheet({
  title,
  text,
  preview,
  onClose,
}: {
  title: string;
  text: string;
  preview: React.ReactNode;
  onClose: () => void;
}) {
  const shareUrl = typeof window !== "undefined" ? window.location.origin : "";
  const [toast, setToast] = useState("");
  return (
    <div className="sheet-backdrop" onClick={onClose}>
      <div className="sheet" onClick={(e) => e.stopPropagation()}>
        <h3>{title}</h3>
        {preview}
        <button
          className="btn btn-pink btn-block"
          onClick={() => window.open(`https://t.me/share/url?url=${encodeURIComponent(shareUrl)}&text=${encodeURIComponent(text)}`, "_blank")}
        >
          Telegram
        </button>
        <button
          className="btn btn-ghost btn-block"
          style={{ marginTop: 8 }}
          onClick={async () => {
            if (navigator.share) {
              await navigator.share({ title: "LoveStory", text }).catch(() => undefined);
            } else {
              await navigator.clipboard.writeText(text);
              setToast("Matn nusxalandi. Instagram Stories uchun joylashtiring.");
            }
          }}
        >
          Instagram Stories
        </button>
        {toast && <p className="ok" style={{ textAlign: "center" }}>{toast}</p>}
      </div>
    </div>
  );
}

function MemoriesScreen() {
  const [items, setItems] = useState<MemoryCard[]>([]);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [openId, setOpenId] = useState<string | null>(null);
  const [shareItem, setShareItem] = useState<MemoryCard | null>(null);
  const fileRef = useRef<HTMLInputElement>(null);

  const load = useCallback(async () => {
    const data = await api<{ memories: MemoryCard[] }>("/api/memories");
    setItems(data.memories);
  }, []);

  useEffect(() => {
    load().catch((err) => setError(err instanceof Error ? err.message : "Xatolik"));
  }, [load]);

  async function addMemory(file: File) {
    setBusy(true);
    setError("");
    try {
      const form = new FormData();
      form.set("file", file);
      form.set("title", file.name.replace(/\.[^.]+$/, "") || "Yangi xotira");
      await api("/api/memories", { method: "POST", body: form });
      await load();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Xatolik");
    } finally {
      setBusy(false);
    }
  }

  if (openId) {
    return <MemoryDetail id={openId} onBack={() => { setOpenId(null); void load(); }} />;
  }

  return (
    <div>
      <p className="eyebrow">THE LITTLE THINGS MATTER</p>
      <h1 className="h1 serif">Bizning xotiralar ♡</h1>
      <p className="lead">Har bir surat - bir hikoya.</p>
      <button className="btn btn-pink btn-block" onClick={() => fileRef.current?.click()} disabled={busy}>
        {busy ? "Kuting..." : "Xotira qo'shish"}
      </button>
      <input
        ref={fileRef}
        type="file"
        accept="image/*,video/*"
        hidden
        onChange={(e) => {
          const file = e.target.files?.[0];
          if (file) void addMemory(file);
          e.target.value = "";
        }}
      />
      {error && <p className="error">{error}</p>}
      {items.length === 0 ? (
        <div className="card empty" style={{ marginTop: 16 }}>Hali xotira yo&apos;q. Birinchi suratni qo&apos;shing ♡</div>
      ) : (
        <div className="grid-2" style={{ marginTop: 16 }}>
          {items.map((item) => (
            <article key={item.id} className="memory-card" onClick={() => setOpenId(item.id)}>
              <MemoryThumb item={item} />
              {item.kind === "video" && <div className="play-badge"><span>▶</span></div>}
              <button
                className="chip left"
                onClick={(e) => {
                  e.stopPropagation();
                  setShareItem(item);
                }}
              >
                ↗
              </button>
              <span className="chip right">💬 {item.commentCount}</span>
              <div className="memory-meta">{item.title}</div>
            </article>
          ))}
        </div>
      )}
      {shareItem && (
        <ShareSheet
          title="Ulashish"
          onClose={() => setShareItem(null)}
          text={`${shareItem.title} — ${formatUzDate(shareItem.createdAt)} · ${shareItem.authorName}`}
          preview={
            <div className="preview-card">
              <MemoryThumb item={shareItem} />
              <p>{formatUzDate(shareItem.createdAt)}</p>
              <h3>{shareItem.title}</h3>
              <p>{shareItem.authorName}</p>
            </div>
          }
        />
      )}
    </div>
  );
}

function MemoryThumb({ item }: { item: MemoryCard }) {
  const src = mediaUrl(item.mediaId);
  const [failed, setFailed] = useState(false);
  if (!src || failed) {
    return <div className="memory-fallback">{item.title}</div>;
  }
  if (item.kind === "video") {
    return <video src={src} muted playsInline onError={() => setFailed(true)} />;
  }
  return <img src={src} alt={item.title} onError={() => setFailed(true)} />;
}

function MemoryDetail({ id, onBack }: { id: string; onBack: () => void }) {
  const [memory, setMemory] = useState<MemoryCard | null>(null);
  const [comments, setComments] = useState<Comment[]>([]);
  const [text, setText] = useState("");
  const [viewer, setViewer] = useState(false);
  const [error, setError] = useState("");

  const load = useCallback(async () => {
    const data = await api<{ memory: MemoryCard; comments: Comment[] }>(`/api/memories/${id}`);
    setMemory({ ...data.memory, commentCount: data.comments.length });
    setComments(data.comments);
  }, [id]);

  useEffect(() => {
    load().catch((err) => setError(err instanceof Error ? err.message : "Xatolik"));
  }, [load]);

  useEffect(() => {
    if (!viewer) return;
    const onKey = (event: KeyboardEvent) => {
      if (event.key === "Escape") setViewer(false);
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [viewer]);

  async function send() {
    if (!text.trim()) return;
    await api(`/api/memories/${id}/comments`, { method: "POST", body: JSON.stringify({ body: text }) });
    setText("");
    await load();
  }

  if (!memory) return <p className="lead">{error || "Yuklanmoqda..."}</p>;
  const src = mediaUrl(memory.mediaId);

  return (
    <div>
      <button className="btn btn-ghost" onClick={onBack}>← Orqaga</button>
      <h1 className="h1 serif" style={{ fontSize: 32 }}>{memory.title}</h1>
      <p className="lead">{formatUzDate(memory.createdAt)} · {memory.authorName}</p>
      <div className="detail-media" onClick={() => setViewer(true)}>
        {memory.kind === "video" ? <video src={src ?? ""} controls /> : <img src={src ?? ""} alt={memory.title} />}
      </div>
      <h2 className="eyebrow" style={{ marginTop: 18 }}>IZOHLAR - {comments.length}</h2>
      {comments.map((comment) => (
        <div className="comment" key={comment.id}>
          <b>{comment.authorName}</b>
          <p style={{ margin: "4px 0 0" }}>{comment.body}</p>
        </div>
      ))}
        <div className="composer">
        <input
          value={text}
          onChange={(e) => setText(e.target.value)}
          placeholder="Mehrli izoh..."
          onKeyDown={(e) => {
            if (e.key === "Enter") void send();
          }}
        />
        <button className="btn btn-pink" onClick={() => void send()} aria-label="Yuborish"><Icon name="send" /></button>
      </div>
      <div className="emoji-row">
        {EMOJIS.map((emoji) => (
          <button key={emoji} onClick={() => setText((v) => v + emoji)}>{emoji}</button>
        ))}
      </div>
      {viewer && src && (
        <div
          className="viewer"
          onClick={() => setViewer(false)}
          onKeyDown={(e) => {
            if (e.key === "Escape") setViewer(false);
          }}
        >
          <button className="viewer-close" aria-label="Yopish" onClick={() => setViewer(false)}>✕</button>
          {memory.kind === "video" ? <video src={src} controls autoPlay onClick={(e) => e.stopPropagation()} /> : <img src={src} alt={memory.title} />}
        </div>
      )}
    </div>
  );
}

function FilmScreen() {
  const [code, setCode] = useState<string | null>(null);
  const [joinCode, setJoinCode] = useState("");
  const [error, setError] = useState("");
  const [joining, setJoining] = useState(false);

  if (code) return <FilmRoom code={code} onLeave={() => setCode(null)} />;

  return (
    <div>
      <p className="eyebrow">A LITTLE DATE NIGHT</p>
      <h1 className="h1 serif">Birga kino ♡</h1>
      <FilmArt />
      <button
        className="btn btn-pink btn-block"
        onClick={async () => {
          try {
            const data = await api<{ code: string }>("/api/rooms", { method: "POST" });
            setCode(data.code);
          } catch (err) {
            setError(err instanceof Error ? err.message : "Xatolik");
          }
        }}
      >
        Xona yaratish
      </button>
      <button className="btn btn-ghost btn-block" style={{ marginTop: 8 }} onClick={() => setJoining((v) => !v)}>
        Xonaga qo&apos;shilish
      </button>
      {joining && (
        <form
          className="card auth-card"
          style={{ marginTop: 12 }}
          onSubmit={async (e) => {
            e.preventDefault();
            try {
              const data = await api<{ code: string }>("/api/rooms/join", {
                method: "POST",
                body: JSON.stringify({ code: joinCode }),
              });
              setCode(data.code);
            } catch (err) {
              setError(err instanceof Error ? err.message : "Xatolik");
            }
          }}
        >
          <label className="field"><span>Xona kodi</span><input value={joinCode} onChange={(e) => setJoinCode(e.target.value)} /></label>
          <button className="btn btn-pink btn-block">Kirish</button>
        </form>
      )}
      {error && <p className="error">{error}</p>}
      <section className="card story-block">
        <p className="eyebrow">BIRGA TOMOSHA</p>
        <p>Xona yarating, kodni juftingizga yuboring va bitta videoni birga oching. Chat orqali yozishingiz mumkin.</p>
      </section>
    </div>
  );
}

function FilmRoom({ code, onLeave }: { code: string; onLeave: () => void }) {
  const [room, setRoom] = useState<RoomState | null>(null);
  const [url, setUrl] = useState("");
  const [chat, setChat] = useState("");
  const [error, setError] = useState("");
  const videoRef = useRef<HTMLVideoElement>(null);
  const fileRef = useRef<HTMLInputElement>(null);
  const applying = useRef(false);

  const load = useCallback(async () => {
    const data = await api<RoomState>(`/api/rooms/${code}`);
    setRoom(data);
    const video = videoRef.current;
    if (video && !applying.current) {
      applying.current = true;
      if (Math.abs(video.currentTime - data.currentTime) > 1.4) video.currentTime = data.currentTime;
      if (data.playing && video.paused) void video.play().catch(() => undefined);
      if (!data.playing && !video.paused) video.pause();
      applying.current = false;
    }
  }, [code]);

  useEffect(() => {
    void load();
    const timer = setInterval(() => void load().catch(() => undefined), 1600);
    return () => clearInterval(timer);
  }, [load]);

  const src = useMemo(() => {
    if (!room) return null;
    if (room.videoMediaId) return mediaUrl(room.videoMediaId);
    return room.videoUrl;
  }, [room]);
  const embed = room?.videoUrl ? youtubeEmbed(room.videoUrl) : null;

  async function syncPlayback(playing: boolean) {
    const video = videoRef.current;
    if (!video || applying.current) return;
    await api(`/api/rooms/${code}`, {
      method: "PATCH",
      body: JSON.stringify({ playing, currentTime: video.currentTime }),
    });
  }

  if (!room) return <p className="lead">Ulanmoqda...</p>;

  return (
    <div>
      <button className="btn btn-ghost" onClick={onLeave}>← Chiqish</button>
      <p className="eyebrow">XONA KODI</p>
      <div className="invite">
        <span className="room-code">{room.code}</span>
        <button className="btn btn-ghost" onClick={() => navigator.clipboard.writeText(room.code)}>Nusxa</button>
      </div>
      <p className="lead">{room.waiting ? "Juftingizni kutyapmiz..." : `${room.partnerName} xonada ♡`}</p>
      {src && !embed && (
        <video
          ref={videoRef}
          src={src}
          controls
          style={{ width: "100%", borderRadius: 20, background: "#000" }}
          onPlay={() => void syncPlayback(true)}
          onPause={() => void syncPlayback(false)}
          onSeeked={() => void syncPlayback(!videoRef.current?.paused)}
        />
      )}
      {embed && (
        <iframe
          title="Video"
          src={embed}
          style={{ width: "100%", height: 240, border: 0, borderRadius: 20 }}
          allow="autoplay; encrypted-media"
        />
      )}
      <label className="field" style={{ marginTop: 12 }}>
        <span>To&apos;g&apos;ridan-to&apos;g&apos;ri video havolasini kiriting</span>
        <input className="plain-input" value={url} onChange={(e) => setUrl(e.target.value)} placeholder="Video havolasi" />
      </label>
      <button
        className="btn btn-pink btn-block"
        onClick={async () => {
          try {
            await api(`/api/rooms/${code}`, { method: "PATCH", body: JSON.stringify({ videoUrl: url }) });
            await load();
          } catch (err) {
            setError(err instanceof Error ? err.message : "Xatolik");
          }
        }}
      >
        Yuklash
      </button>
      <button className="btn btn-ghost btn-block" style={{ marginTop: 8 }} onClick={() => fileRef.current?.click()}>
        Telefondan video tanlash
      </button>
      <input
        ref={fileRef}
        type="file"
        accept="video/*"
        hidden
        onChange={async (e) => {
          const file = e.target.files?.[0];
          if (!file) return;
          const form = new FormData();
          form.set("file", file);
          try {
            await api(`/api/rooms/${code}/video`, { method: "POST", body: form });
            await load();
          } catch (err) {
            setError(err instanceof Error ? err.message : "Xatolik");
          }
        }}
      />
      {error && <p className="error">{error}</p>}
      <section className="card story-block">
        <h2>Chat ♡</h2>
        <div className="chat">
          {room.messages.length === 0 && <p className="muted">Birinchi xabarni yozing ♡</p>}
          {room.messages.map((message) => (
            <div key={message.id} className={`bubble ${message.mine ? "mine" : ""}`}>
              <small>{message.authorName}</small>
              <div>{message.body}</div>
            </div>
          ))}
        </div>
        <div className="composer">
          <input
            value={chat}
            onChange={(e) => setChat(e.target.value)}
            placeholder="Birinchi xabarni yozing ♡"
            onKeyDown={async (e) => {
              if (e.key !== "Enter" || !chat.trim()) return;
              await api(`/api/rooms/${code}/messages`, { method: "POST", body: JSON.stringify({ body: chat }) });
              setChat("");
              await load();
            }}
          />
          <button
            className="btn btn-pink"
            aria-label="Yuborish"
            onClick={async () => {
              if (!chat.trim()) return;
              await api(`/api/rooms/${code}/messages`, { method: "POST", body: JSON.stringify({ body: chat }) });
              setChat("");
              await load();
            }}
          >
            <Icon name="send" />
          </button>
        </div>
      </section>
    </div>
  );
}

function ProfileScreen({
  user,
  theme,
  onTheme,
  onRefresh,
  onLogout,
}: {
  user: User;
  theme: Theme;
  onTheme: (theme: Theme) => Promise<void>;
  onRefresh: () => Promise<unknown>;
  onLogout: () => Promise<void>;
}) {
  const [modal, setModal] = useState<"name" | "username" | "email" | "password" | "version" | null>(null);
  const [error, setError] = useState("");
  const [versionText, setVersionText] = useState("");
  const fileRef = useRef<HTMLInputElement>(null);

  async function saveField(field: "fullName" | "username" | "email", value: string) {
    setError("");
    try {
      await api("/api/profile", { method: "PATCH", body: JSON.stringify({ [field]: value }) });
      await onRefresh();
      setModal(null);
    } catch (err) {
      setError(err instanceof Error ? err.message : "Xatolik");
    }
  }

  return (
    <div>
      <div style={{ textAlign: "center", marginBottom: 16 }}>
        <button className="avatar" style={{ margin: "0 auto 10px", width: 86, height: 86 }} onClick={() => fileRef.current?.click()}>
          {user.avatarMediaId ? <img src={mediaUrl(user.avatarMediaId) ?? ""} alt="" /> : initials(user.fullName)}
        </button>
        <h1 className="h1 serif">{firstName(user.fullName)}</h1>
        <input
          ref={fileRef}
          type="file"
          accept="image/*"
          hidden
          onChange={async (e) => {
            const file = e.target.files?.[0];
            if (!file) return;
            const form = new FormData();
            form.set("file", file);
            await api("/api/profile/avatar", { method: "POST", body: form });
            await onRefresh();
          }}
        />
      </div>
      <section className="card" style={{ padding: "6px 16px" }}>
        <button className="profile-row" onClick={() => setModal("name")}><span>Ism</span><span className="muted">{user.fullName}</span></button>
        <button className="profile-row" onClick={() => setModal("username")}><span>Username</span><span className="muted">{user.username}</span></button>
        <button className="profile-row" onClick={() => setModal("email")}><span>Email</span><span className="muted">{user.email}</span></button>
        <button className="profile-row" onClick={() => setModal("password")}><span>Parol</span><span className="muted">••••••</span></button>
      </section>
      <section className="card story-block">
        <p className="eyebrow">KO&apos;RINISH</p>
        <div className="theme-toggle">
          <button className={`btn btn-ghost ${theme === "light" ? "active" : ""}`} onClick={() => void onTheme("light")}>Kunduzgi</button>
          <button className={`btn btn-ghost ${theme === "dark" ? "active" : ""}`} onClick={() => void onTheme("dark")}>Tungi</button>
        </div>
      </section>
      <button
        className="btn btn-ghost btn-block"
        style={{ marginTop: 12 }}
        onClick={async () => {
          try {
            const data = await api<{ version: string; ok: boolean }>("/api/version");
            setVersionText(`LoveStory ${data.version} — ilova yangilangan.`);
            setModal("version");
          } catch {
            setVersionText("Versiyani tekshirib bo'lmadi.");
            setModal("version");
          }
        }}
      >
        Yangilanishni tekshirish
      </button>
      <button className="btn btn-pink btn-block" style={{ marginTop: 10 }} onClick={() => void onLogout()}>Chiqish</button>

      {modal && modal !== "password" && modal !== "version" && (
        <EditModal
          title={modal === "name" ? "Ismni o'zgartirish" : modal === "username" ? "Username" : "Email"}
          defaultValue={modal === "name" ? user.fullName : modal === "username" ? user.username : user.email}
          error={error}
          onClose={() => setModal(null)}
          onSave={(value) => saveField(modal === "name" ? "fullName" : modal, value)}
        />
      )}
      {modal === "password" && (
        <PasswordModal
          error={error}
          onClose={() => setModal(null)}
          onSave={async (current, next, repeat) => {
            setError("");
            try {
              await api("/api/profile/password", { method: "POST", body: JSON.stringify({ current, next, repeat }) });
              setModal(null);
            } catch (err) {
              setError(err instanceof Error ? err.message : "Xatolik");
            }
          }}
        />
      )}
      {modal === "version" && (
        <div className="modal" onClick={() => setModal(null)}>
          <div className="card" onClick={(e) => e.stopPropagation()}>
            <h3 className="serif">Yangilanish</h3>
            <p className="ok">{versionText}</p>
            <button className="btn btn-pink btn-block" onClick={() => setModal(null)}>Yopish</button>
          </div>
        </div>
      )}
    </div>
  );
}

function EditModal({
  title,
  defaultValue,
  error,
  onClose,
  onSave,
}: {
  title: string;
  defaultValue: string;
  error: string;
  onClose: () => void;
  onSave: (value: string) => Promise<void>;
}) {
  const [value, setValue] = useState(defaultValue);
  return (
    <div className="modal" onClick={onClose}>
      <div className="card" onClick={(e) => e.stopPropagation()}>
        <h3>{title}</h3>
        <input className="plain-input" value={value} onChange={(e) => setValue(e.target.value)} />
        {error && <p className="error">{error}</p>}
        <button className="btn btn-pink btn-block" style={{ marginTop: 12 }} onClick={() => void onSave(value)}>Saqlash</button>
      </div>
    </div>
  );
}

function PasswordModal({
  error,
  onClose,
  onSave,
}: {
  error: string;
  onClose: () => void;
  onSave: (current: string, next: string, repeat: string) => Promise<void>;
}) {
  const [current, setCurrent] = useState("");
  const [next, setNext] = useState("");
  const [repeat, setRepeat] = useState("");
  return (
    <div className="modal" onClick={onClose}>
      <div className="card" onClick={(e) => e.stopPropagation()}>
        <h3>Parolni o&apos;zgartirish</h3>
        <label className="field"><span>Joriy parol</span><input type="password" value={current} onChange={(e) => setCurrent(e.target.value)} /></label>
        <label className="field"><span>Yangi parol</span><input type="password" value={next} onChange={(e) => setNext(e.target.value)} /></label>
        <label className="field"><span>Takrorlang</span><input type="password" value={repeat} onChange={(e) => setRepeat(e.target.value)} /></label>
        {error && <p className="error">{error}</p>}
        <button className="btn btn-pink btn-block" onClick={() => void onSave(current, next, repeat)}>Saqlash</button>
      </div>
    </div>
  );
}
