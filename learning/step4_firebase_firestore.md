# Step 4 — Firebase & Firestore

> Firebase replaces your Google Apps Script backend. Firestore is its real-time database. No server needed — Firebase handles everything.

---

## Lesson 4.1 — What is Firebase?

Your Flutter app calls a **Google Apps Script URL** to get data from Google Sheets.

In the Expo app, we replace that with **Firebase**:

| Old (Flutter) | New (Expo) |
|---|---|
| Google Sheets | **Firestore** (Firebase's database) |
| Google Drive (photos) | **Firebase Storage** (for images) |
| Apps Script URL | **Firebase SDK** (direct calls, no URL) |
| No auth | **Firebase Auth** (optional, for admin) |

**Why Firebase over Apps Script?**
- Faster — no Script URL delay
- Real-time updates — data changes appear instantly
- Better for mobile apps
- Free for small apps

---

## Lesson 4.2 — Firestore Data Structure

Firestore stores data in **Collections** → **Documents** (like folders → files).

Think of it like this:

```
Firestore Database
│
├── members/                    ← Collection (like a Google Sheet tab)
│   ├── member_001              ← Document (like one row)
│   │   ├── name: "Dipak"
│   │   ├── position: "President"
│   │   ├── phone: "9999999999"
│   │   ├── photo: "https://..."
│   │   ├── dob: "01/01/2000"
│   │   ├── doj: "01/01/2022"
│   │   └── address: "Lunawada"
│   │
│   └── member_002
│       ├── name: "Raj"
│       └── ...
│
├── highlights/                 ← Dashboard slider photos
│   └── main
│       └── photos: ["url1", "url2", "url3"]
│
├── events/                     ← Events list
│   └── event_001
│       ├── title: "Shakotsav"
│       ├── date: "Jan 2026"
│       └── photos: ["url1", "url2"]
│
└── attendance/                 ← Attendance records
    └── dipak_kachhia
        ├── name: "Dipak"
        ├── totalSessions: 10
        ├── score: 8
        └── history: [
              { date: "01 Jan 2026", status: "Present", color: "green" },
              { date: "15 Jan 2026", status: "Absent",  color: "red" }
            ]
```

---

## Lesson 4.3 — Firebase Setup (One Time)

### Step 1: Create Firebase Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Click **"Add project"** → name it `nndym-attendance`
3. Disable Google Analytics (not needed) → **Create project**

### Step 2: Add Web App
1. Click the **`</>`** icon (Web app)
2. Give it a nickname: `attendance-app`
3. Click **Register app**
4. Copy the config object — it looks like this:

```js
const firebaseConfig = {
  apiKey: "AIzaSy...",
  authDomain: "nndym-attendance.firebaseapp.com",
  projectId: "nndym-attendance",
  storageBucket: "nndym-attendance.appspot.com",
  messagingSenderId: "123456789",
  appId: "1:123456789:web:abc123"
};
```

### Step 3: Enable Firestore
1. In Firebase Console → **Firestore Database** → **Create database**
2. Choose **"Start in test mode"** (allows read/write without login — fine for now)
3. Choose a location → **Done**

### Step 4: Install Firebase in your Expo project
```bash
npm install firebase
```

### Step 5: Create `firebase.js` in your project root

```js
// firebase.js
import { initializeApp } from 'firebase/app';
import { getFirestore } from 'firebase/firestore';

const firebaseConfig = {
  apiKey: "YOUR_API_KEY",
  authDomain: "YOUR_AUTH_DOMAIN",
  projectId: "YOUR_PROJECT_ID",
  storageBucket: "YOUR_STORAGE_BUCKET",
  messagingSenderId: "YOUR_SENDER_ID",
  appId: "YOUR_APP_ID"
};

const app = initializeApp(firebaseConfig);
export const db = getFirestore(app);
```

> Replace the values with your actual config from Step 2.

---

## Lesson 4.4 — Reading Data from Firestore

### Get all documents from a collection (like `getMembers`):

```js
import { collection, getDocs } from 'firebase/firestore';
import { db } from '../firebase';

const fetchMembers = async () => {
  try {
    const querySnapshot = await getDocs(collection(db, 'members'));

    const membersList = querySnapshot.docs.map((doc) => ({
      id: doc.id,      // the document ID
      ...doc.data()    // spread all fields: name, position, phone, etc.
    }));

    console.log(membersList);
    // [{ id: "member_001", name: "Dipak", position: "President", ... }]

  } catch (error) {
    console.log("Error fetching members:", error);
  }
};
```

### Get a specific document (like `getAttendance` for one member):

```js
import { doc, getDoc } from 'firebase/firestore';
import { db } from '../firebase';

const fetchAttendance = async (memberName) => {
  try {
    // Convert name to document ID format
    const docId = memberName.toLowerCase().replace(" ", "_");
    const docRef = doc(db, 'attendance', docId);
    const docSnap = await getDoc(docRef);

    if (docSnap.exists()) {
      const data = docSnap.data();
      console.log("Attendance:", data);
      // { name: "Dipak", score: 8, totalSessions: 10, history: [...] }
    } else {
      console.log("Member not found!");
    }
  } catch (error) {
    console.log("Error:", error);
  }
};
```

### Full example — MembersScreen with real Firebase:

```jsx
import { useState, useEffect } from 'react';
import { View, Text, FlatList, ActivityIndicator, StyleSheet } from 'react-native';
import { collection, getDocs } from 'firebase/firestore';
import { db } from '../firebase';

const MembersScreen = () => {
  const [members, setMembers]     = useState([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    fetchMembers();
  }, []);

  const fetchMembers = async () => {
    try {
      const querySnapshot = await getDocs(collection(db, 'members'));
      const list = querySnapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
      setMembers(list);
    } catch (error) {
      console.log("Error:", error);
    } finally {
      setIsLoading(false);
    }
  };

  if (isLoading) {
    return <View style={styles.centered}><ActivityIndicator size="large" color="#3f51b5" /></View>;
  }

  return (
    <FlatList
      data={members}
      keyExtractor={(item) => item.id}
      contentContainerStyle={{ padding: 16 }}
      renderItem={({ item }) => (
        <View style={styles.card}>
          <Text style={styles.name}>{item.name}</Text>
          <Text style={styles.position}>{item.position}</Text>
        </View>
      )}
    />
  );
};

const styles = StyleSheet.create({
  centered: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  card: { backgroundColor: 'white', padding: 16, borderRadius: 12, marginBottom: 10, elevation: 2 },
  name: { fontSize: 16, fontWeight: 'bold' },
  position: { fontSize: 13, color: '#888' },
});

export default MembersScreen;
```

---

## Lesson 4.5 — Writing Data to Firestore

### Add a new document:

```js
import { collection, addDoc } from 'firebase/firestore';
import { db } from '../firebase';

const addMember = async () => {
  try {
    await addDoc(collection(db, 'members'), {
      name: "Suresh",
      position: "Member",
      phone: "6666666666",
      photo: "",
      dob: "01/01/1998",
      doj: "01/01/2023",
      address: "Lunawada"
    });
    console.log("Member added!");
  } catch (error) {
    console.log("Error:", error);
  }
};
```

### Update an existing document:

```js
import { doc, updateDoc } from 'firebase/firestore';
import { db } from '../firebase';

const updateMember = async (docId) => {
  const docRef = doc(db, 'members', docId);
  await updateDoc(docRef, {
    position: "Secretary"  // only updates this field, others unchanged
  });
};
```

---

## Lesson 4.6 — Firestore vs Your Apps Script

Here's a direct comparison of what changes:

**Old Flutter code:**
```dart
// Gets all members from Apps Script
String url = "$SCRIPT_URL?action=getMembers";
var response = await http.get(Uri.parse(url));
var data = jsonDecode(response.body);
List<dynamic> members = data['members'];
```

**New Expo code:**
```js
// Gets all members from Firestore
const querySnapshot = await getDocs(collection(db, 'members'));
const members = querySnapshot.docs.map((doc) => ({ id: doc.id, ...doc.data() }));
```

**Old Flutter code (attendance check):**
```dart
String url = "$SCRIPT_URL?name=${_nameController.text.trim()}";
var response = await http.get(Uri.parse(url));
var data = jsonDecode(response.body);
```

**New Expo code:**
```js
const docId = name.toLowerCase().replace(" ", "_");
const docSnap = await getDoc(doc(db, 'attendance', docId));
const data = docSnap.data();
```

---

## Practice Exercise

Write a function that:
1. Fetches all members from Firestore
2. Filters only the committee members (position !== "Member")  
3. Returns the filtered list

```js
import { collection, getDocs } from 'firebase/firestore';
import { db } from '../firebase';

const fetchCommitteeMembers = async () => {
  try {
    const querySnapshot = await getDocs(collection(db, 'members'));

    const allMembers = querySnapshot.docs.map((doc) => ({
      id: doc.id,
      ...doc.data()
    }));

    // Filter — same logic as your Flutter app!
    const committee = allMembers.filter(
      (member) => member.position.toLowerCase() !== "member"
    );

    return committee;

  } catch (error) {
    console.log("Error:", error);
    return [];
  }
};
```

> Notice: the `.filter()` logic is identical to what we learned in Step 1!  
> `allMembers.filter((m) => m.position !== "Member")`

---

## Quick Reference

| Task | Firestore Code |
|---|---|
| Get all docs in collection | `getDocs(collection(db, 'members'))` |
| Get one specific doc | `getDoc(doc(db, 'members', 'member_001'))` |
| Add a new doc | `addDoc(collection(db, 'members'), { ... })` |
| Update a doc | `updateDoc(doc(db, 'members', id), { ... })` |
| Delete a doc | `deleteDoc(doc(db, 'members', id))` |
| Check if doc exists | `docSnap.exists()` |
| Read doc data | `docSnap.data()` |
| Map docs to array | `querySnapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }))` |

---

## Next Step

You're now ready to build the actual app. Move on to:

**[Step 5 — Building the Expo App](./step5_building_the_app.md)**
