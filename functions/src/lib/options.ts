import { setGlobalOptions } from "firebase-functions/v2";

// Gleiche Region wie die Firestore-Datenbank. maxInstances deckelt die Kosten.
setGlobalOptions({ region: "europe-west3", maxInstances: 10 });
