# Step 3 — React Native & Expo Basics

> React Native translates your JavaScript into real native UI. Expo is a toolset that makes React Native easy to use without any complex setup.

---

## Lesson 3.1 — React Native vs Web React

React (web) uses HTML tags like `<div>`, `<p>`, `<img>`.  
React Native uses its **own components** that map to real native UI elements.

| Web HTML | React Native | Flutter Equivalent |
|---|---|---|
| `<div>` | `<View>` | `Container` / `Column` / `Row` |
| `<p>`, `<span>` | `<Text>` | `Text` |
| `<img>` | `<Image>` | `Image.network()` |
| `<input>` | `<TextInput>` | `TextField` |
| `<button>` | `<TouchableOpacity>` | `ElevatedButton` |
| `<ul><li>` | `<FlatList>` | `ListView.builder` |
| `<div style="">` | `StyleSheet.create({})` | `Container(decoration: ...)` |

> **Rule:** In React Native, **every piece of text MUST be inside `<Text>`**. You cannot put raw text directly inside `<View>`.

---

## Lesson 3.2 — Core Components

### View — Your basic container
```jsx
import { View } from 'react-native';

// Like Flutter's Column or Container
<View style={{ flex: 1, padding: 16 }}>
  {/* children go here */}
</View>
```

### Text — All text must use this
```jsx
import { Text } from 'react-native';

<Text style={{ fontSize: 18, fontWeight: 'bold', color: '#3f51b5' }}>
  NNDYM Lunawada
</Text>
```

### Image — For displaying photos
```jsx
import { Image } from 'react-native';

// From a URL (like your member photos)
<Image
  source={{ uri: "https://drive.google.com/thumbnail?id=abc&sz=w200" }}
  style={{ width: 70, height: 70, borderRadius: 35 }}
/>

// Local image (from your project files)
<Image source={require('./assets/logo.png')} style={{ width: 100, height: 100 }} />
```

### TextInput — For the attendance login
```jsx
import { TextInput } from 'react-native';

const [name, setName] = useState("");

<TextInput
  value={name}
  onChangeText={(text) => setName(text)}
  placeholder="Enter Your Name"
  style={{
    borderWidth: 1,
    borderColor: '#ccc',
    padding: 12,
    borderRadius: 8,
  }}
/>
```

### TouchableOpacity — Tappable buttons
```jsx
import { TouchableOpacity, Text } from 'react-native';

<TouchableOpacity
  onPress={() => console.log("Pressed!")}
  style={{ backgroundColor: '#3f51b5', padding: 16, borderRadius: 8 }}
>
  <Text style={{ color: 'white', textAlign: 'center' }}>Check Attendance</Text>
</TouchableOpacity>
```

### ActivityIndicator — Loading spinner
```jsx
import { ActivityIndicator } from 'react-native';

// Like Flutter's CircularProgressIndicator
<ActivityIndicator size="large" color="#3f51b5" />
```

---

## Lesson 3.3 — Styling in React Native

No CSS files in React Native. Instead, you use **StyleSheet** — JavaScript objects that look like CSS.

```jsx
import { StyleSheet, View, Text } from 'react-native';

const MemberCard = ({ name, position }) => {
  return (
    <View style={styles.card}>
      <Text style={styles.name}>{name}</Text>
      <Text style={styles.position}>{position}</Text>
    </View>
  );
};

// Styles defined OUTSIDE the component
const styles = StyleSheet.create({
  card: {
    backgroundColor: 'white',
    padding: 16,
    borderRadius: 12,
    marginBottom: 10,
    elevation: 3,        // Android shadow
    shadowColor: '#000', // iOS shadow
    shadowOpacity: 0.1,
    shadowRadius: 4,
  },
  name: {
    fontSize: 16,
    fontWeight: 'bold',
    color: '#333',
  },
  position: {
    fontSize: 13,
    color: '#888',
    marginTop: 4,
  },
});
```

### Flex Layout (like Flutter's Column/Row)

React Native uses **Flexbox** for layout. The default direction is **column** (top to bottom).

```jsx
// Column (default) — items stacked vertically
<View style={{ flexDirection: 'column' }}>
  <Text>Item 1</Text>
  <Text>Item 2</Text>
</View>

// Row — items side by side
<View style={{ flexDirection: 'row', justifyContent: 'space-between' }}>
  <Text>Left</Text>
  <Text>Right</Text>
</View>

// Fill remaining space (like Flutter's Expanded)
<View style={{ flex: 1 }}>
  <Text>I fill the space</Text>
</View>
```

| Flutter | React Native Style |
|---|---|
| `Column` | `flexDirection: 'column'` (default) |
| `Row` | `flexDirection: 'row'` |
| `MainAxisAlignment.spaceBetween` | `justifyContent: 'space-between'` |
| `CrossAxisAlignment.center` | `alignItems: 'center'` |
| `Expanded()` | `flex: 1` |
| `Padding(padding: EdgeInsets.all(16))` | `padding: 16` |
| `SizedBox(height: 20)` | `marginBottom: 20` |
| `BorderRadius.circular(12)` | `borderRadius: 12` |

---

## Lesson 3.4 — FlatList (Your ListView.builder)

```jsx
import { FlatList, View, Text, StyleSheet } from 'react-native';

const MembersScreen = () => {
  const members = [
    { id: "1", name: "Dipak", position: "President", phone: "9999" },
    { id: "2", name: "Raj",   position: "Member",    phone: "8888" },
    { id: "3", name: "Amit",  position: "Secretary", phone: "7777" },
  ];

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
  card: {
    backgroundColor: 'white',
    padding: 16,
    borderRadius: 12,
    marginBottom: 10,
    elevation: 2,
  },
  name:     { fontSize: 16, fontWeight: 'bold' },
  position: { fontSize: 13, color: '#888' },
});
```

### Horizontal FlatList (for committee cards on Dashboard):

```jsx
// Like Flutter's ListView(scrollDirection: Axis.horizontal)
<FlatList
  data={committeeMembers}
  horizontal={true}                    // <-- makes it scroll sideways
  showsHorizontalScrollIndicator={false}
  keyExtractor={(item) => item.id}
  renderItem={({ item }) => (
    <CommitteeCard name={item.name} role={item.position} />
  )}
/>
```

---

## Lesson 3.5 — ScrollView

For screens that need to scroll but don't have a list (like your Dashboard):

```jsx
import { ScrollView } from 'react-native';

// Like Flutter's SingleChildScrollView
<ScrollView>
  <WelcomeSection />
  <HighlightsSlider />
  <CommitteeSection />
</ScrollView>
```

> Use `ScrollView` when you have **mixed content** (not a list).  
> Use `FlatList` when you have a **repeating list** of items.

---

## Lesson 3.6 — Expo Setup & Project Structure

### How to create an Expo app:
```bash
npx create-expo-app AttendanceApp
cd AttendanceApp
npx expo start
```

This opens a QR code. Scan it with **Expo Go** app on your phone to see the app live!

### Project structure we'll use:

```
AttendanceApp/
├── App.js                  ← Entry point (sets up navigation)
├── firebase.js             ← Firebase configuration
├── screens/
│   ├── DashboardScreen.js
│   ├── AttendanceScreen.js
│   ├── MembersScreen.js
│   ├── EventsScreen.js
│   └── GalleryScreen.js
├── components/
│   └── CommitteeCard.js    ← Reusable card component
├── app.json                ← App config (name, icon, etc.)
└── package.json            ← Dependencies
```

### Key packages we'll install:
```bash
# Navigation (like Flutter's Navigator/Routes)
npm install @react-navigation/native @react-navigation/drawer

# Firebase
npm install firebase

# For opening WhatsApp links
npm install expo-linking

# For image slider on Dashboard
npm install react-native-pager-view
```

---

## Lesson 3.7 — Navigation (Drawer Menu)

Your Flutter app uses a `Drawer`. In Expo, we use **React Navigation's Drawer Navigator**.

```jsx
// App.js — the entry point

import { NavigationContainer } from '@react-navigation/native';
import { createDrawerNavigator } from '@react-navigation/drawer';

import DashboardScreen  from './screens/DashboardScreen';
import AttendanceScreen from './screens/AttendanceScreen';
import MembersScreen    from './screens/MembersScreen';
import EventsScreen     from './screens/EventsScreen';

const Drawer = createDrawerNavigator();

export default function App() {
  return (
    <NavigationContainer>
      <Drawer.Navigator initialRouteName="Dashboard">
        <Drawer.Screen name="Dashboard"  component={DashboardScreen} />
        <Drawer.Screen name="Attendance" component={AttendanceScreen} />
        <Drawer.Screen name="Members"    component={MembersScreen} />
        <Drawer.Screen name="Events"     component={EventsScreen} />
      </Drawer.Navigator>
    </NavigationContainer>
  );
}
```

> Expo automatically gives you a hamburger menu (☰) on the top left — swipe from the left edge to open it, just like your Flutter drawer!

---

## Practice Exercise

Write a complete screen component for a simple Member List (without Firebase yet — use hardcoded data):

**Requirements:**
- Shows a loading spinner for 1.5 seconds (use `setTimeout`)
- Then shows a `FlatList` of 3 members
- Each member card shows: name (bold) + position (grey)
- Tapping a card shows an `Alert` with the member's name

```jsx
import { useState, useEffect } from 'react';
import { View, Text, FlatList, TouchableOpacity, StyleSheet, ActivityIndicator, Alert } from 'react-native';

const MembersScreen = () => {
  const [isLoading, setIsLoading] = useState(true);
  const [members, setMembers]     = useState([]);

  useEffect(() => {
    setTimeout(() => {
      setMembers([
        { id: "1", name: "Dipak", position: "President" },
        { id: "2", name: "Raj",   position: "Member" },
        { id: "3", name: "Amit",  position: "Secretary" },
      ]);
      setIsLoading(false);
    }, 1500);
  }, []);

  if (isLoading) {
    return (
      <View style={styles.centered}>
        <ActivityIndicator size="large" color="#3f51b5" />
      </View>
    );
  }

  return (
    <FlatList
      data={members}
      keyExtractor={(item) => item.id}
      contentContainerStyle={{ padding: 16 }}
      renderItem={({ item }) => (
        <TouchableOpacity
          style={styles.card}
          onPress={() => Alert.alert("Member", `You tapped on ${item.name}`)}
        >
          <Text style={styles.name}>{item.name}</Text>
          <Text style={styles.position}>{item.position}</Text>
        </TouchableOpacity>
      )}
    />
  );
};

const styles = StyleSheet.create({
  centered: { flex: 1, justifyContent: 'center', alignItems: 'center' },
  card: {
    backgroundColor: 'white',
    padding: 16,
    borderRadius: 12,
    marginBottom: 10,
    elevation: 3,
  },
  name:     { fontSize: 16, fontWeight: 'bold', color: '#222' },
  position: { fontSize: 13, color: '#888', marginTop: 4 },
});

export default MembersScreen;
```

**Trace through it:**
1. Load → `isLoading = true` → shows spinner
2. After 1.5s → `setMembers([...])` + `setIsLoading(false)` 
3. Re-render → `FlatList` shows 3 cards
4. Tap "Dipak" → Alert says "You tapped on Dipak"

---

## Quick Reference

| Concept | What it does |
|---|---|
| `<View>` | Container (Column by default) |
| `<Text>` | All text must use this |
| `<Image source={{ uri: url }}>` | Network image |
| `<TextInput onChangeText={...}>` | Text field |
| `<TouchableOpacity onPress={...}>` | Tappable button |
| `<FlatList data={...} renderItem={...}>` | Scrollable list |
| `<ScrollView>` | Scrollable container (for mixed content) |
| `<ActivityIndicator>` | Loading spinner |
| `StyleSheet.create({})` | Define styles |
| `Alert.alert("Title", "Message")` | Show a popup |

---

## Next Step

Once you're comfortable with the practice exercise, move on to:

**[Step 4 — Firebase & Firestore](./step4_firebase_firestore.md)**
