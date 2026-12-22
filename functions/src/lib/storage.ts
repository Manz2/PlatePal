import type { Storage } from "firebase-admin/storage";

export type Bucket = ReturnType<Storage["bucket"]>;
export type StorageFile = ReturnType<Bucket["file"]>;
