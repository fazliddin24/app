export type Theme = "dark" | "light";

export type User = {
  id: string;
  fullName: string;
  username: string;
  email: string;
  avatarMediaId: string | null;
  theme: Theme;
};

export type CoupleMember = {
  id: string;
  fullName: string;
  avatarMediaId: string | null;
};

export type Couple = {
  id: string;
  inviteCode: string;
  nameA: string;
  nameB: string;
  startDate: string;
  photoMediaId: string | null;
  memberCount: number;
  members: CoupleMember[];
};

export type MemoryCard = {
  id: string;
  title: string;
  mediaId: string;
  kind: "image" | "video";
  createdAt: string;
  authorName: string;
  commentCount: number;
};

export type Comment = {
  id: string;
  body: string;
  createdAt: string;
  authorName: string;
};

export type RoomMessage = {
  id: string;
  body: string;
  createdAt: string;
  authorName: string;
  mine: boolean;
};

export type RoomState = {
  code: string;
  videoUrl: string | null;
  videoMediaId: string | null;
  playing: boolean;
  currentTime: number;
  playbackUpdatedAt: string;
  partnerName: string | null;
  partnerOnline: boolean;
  waiting: boolean;
  messages: RoomMessage[];
};

export type Tab = "home" | "memories" | "film" | "profile";
