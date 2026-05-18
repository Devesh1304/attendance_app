# Step 2 — React Basics

> React is the JavaScript library that Expo is built on. Master this and Expo will feel natural.

---

## Lesson 2.1 — What is a Component?

In Flutter, you have **Widgets**. In React, you have **Components**. Same idea — a reusable piece of UI.

**Flutter Widget:**
```dart
class MemberCard extends StatelessWidget {
  Widget build(BuildContext context) {
    return Card(child: Text("Dipak"));
  }
}
```

**React Component (same idea, different syntax):**
```jsx
const MemberCard = () => {
  return (
    <View>
      <Text>Dipak</Text>
    </View>
  );
};
```

> Every component is just an **arrow function that returns UI**.

---

## Lesson 2.2 — JSX (HTML inside JavaScript)

JSX looks like HTML but it runs inside JavaScript. This is how React describes UI.

```jsx
// This is JSX
const MyComponent = () => {
  return (
    <View>
      <Text>Hello World</Text>
    </View>
  );
};
```

### Rules of JSX

**Rule 1: Always return ONE parent element**
```jsx
// WRONG ❌ — two parents
return (
  <Text>Hello</Text>
  <Text>World</Text>
);

// CORRECT ✅ — wrap in one parent
return (
  <View>
    <Text>Hello</Text>
    <Text>World</Text>
  </View>
);
```

**Rule 2: Use `{}` to write JavaScript inside JSX**
```jsx
const name = "Dipak";
const age = 22;

return (
  <View>
    <Text>Name: {name}</Text>
    <Text>Age: {age}</Text>
    <Text>Born: {2026 - age}</Text>
  </View>
);
```

**Rule 3: `className` becomes `style` in React Native (more on this in Step 3)**

---

## Lesson 2.3 — Props (Passing Data to Components)

In Flutter you pass data via constructor parameters. In React you use **props**.

**Flutter:**
```dart
MemberCard(name: "Dipak", position: "President")
```

**React:**
```jsx
// Define the component with props
const MemberCard = ({ name, position }) => {
  return (
    <View>
      <Text>{name}</Text>
      <Text>{position}</Text>
    </View>
  );
};

// Use it and pass props
<MemberCard name="Dipak" position="President" />
<MemberCard name="Raj" position="Member" />
```

> Notice: we use **destructuring** from Step 1 to pull `name` and `position` out of props!

### Real Example from your app:

```jsx
// CommitteeCard component (like your Flutter _CommitteeCard)
const CommitteeCard = ({ name, role, photoUrl }) => {
  return (
    <View>
      <Image source={{ uri: photoUrl }} style={{ width: 70, height: 70, borderRadius: 35 }} />
      <Text>{name}</Text>
      <Text>{role}</Text>
    </View>
  );
};

// Using it in Dashboard:
<CommitteeCard name="Dipak" role="President" photoUrl="https://..." />
<CommitteeCard name="Raj"   role="Member"    photoUrl="https://..." />
```

---

## Lesson 2.4 — useState (Making Things Dynamic)

In Flutter, `setState()` rebuilds the UI. In React, `useState` does the same job.

**Flutter:**
```dart
bool _isLoading = true;

setState(() {
  _isLoading = false;
});
```

**React useState:**
```jsx
import { useState } from 'react';

const MyComponent = () => {
  // [currentValue, functionToChangeIt] = useState(initialValue)
  const [isLoading, setIsLoading] = useState(true);
  const [name, setName]           = useState("");
  const [members, setMembers]     = useState([]);

  // To change the value:
  setIsLoading(false);
  setName("Dipak");
  setMembers([{ name: "Dipak" }, { name: "Raj" }]);
};
```

### Real Example — Attendance Login:

```jsx
const AttendanceScreen = () => {
  const [name, setName]           = useState("");       // text input value
  const [isLoading, setIsLoading] = useState(false);   // button loading state
  const [isLoggedIn, setIsLoggedIn] = useState(false); // show login or dashboard

  return (
    <View>
      <TextInput
        value={name}
        onChangeText={(text) => setName(text)}  // updates name on every keystroke
        placeholder="Enter Your Name"
      />
      <Button title="Check Attendance" onPress={() => setIsLoggedIn(true)} />
    </View>
  );
};
```

> Every time you call `setName(...)` or `setIsLoggedIn(...)`, the component **re-renders** automatically — just like `setState()` in Flutter.

---

## Lesson 2.5 — useEffect (Running Code on Load)

In Flutter, you put startup code in `initState()`. In React, you use `useEffect`.

**Flutter:**
```dart
@override
void initState() {
  super.initState();
  _fetchMembers(); // runs once when screen opens
}
```

**React useEffect:**
```jsx
import { useState, useEffect } from 'react';

const MembersScreen = () => {
  const [members, setMembers] = useState([]);

  useEffect(() => {
    fetchMembers(); // runs once when component mounts
  }, []); // <-- the [] means "run only once on load"

  const fetchMembers = async () => {
    // fetch data here...
  };
};
```

### The `[]` dependency array explained:

```jsx
useEffect(() => { ... }, []);         // Run ONCE on load (like initState)
useEffect(() => { ... }, [name]);     // Run whenever 'name' changes
useEffect(() => { ... });             // Run on EVERY render (usually avoid this)
```

### Real Example — Fetching Members from Firebase:

```jsx
const MembersScreen = () => {
  const [members, setMembers] = useState([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    fetchMembers();
  }, []);

  const fetchMembers = async () => {
    try {
      // Firebase fetch will go here (Step 4)
      const data = await getMembers();
      setMembers(data);
    } catch (error) {
      console.log("Error:", error);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <View>
      {isLoading ? <Text>Loading...</Text> : <Text>{members.length} Members</Text>}
    </View>
  );
};
```

---

## Lesson 2.6 — Conditional Rendering

In Flutter: `_isLoading ? CircularProgressIndicator() : MyWidget()`

In React: **same ternary operator, same idea.**

```jsx
const MembersScreen = () => {
  const [isLoading, setIsLoading] = useState(true);
  const [members, setMembers]     = useState([]);

  return (
    <View>
      {/* If loading, show spinner. Else show list. */}
      {isLoading ? (
        <ActivityIndicator size="large" color="indigo" />
      ) : members.length === 0 ? (
        <Text>No Members Found</Text>
      ) : (
        <Text>{members.length} members loaded!</Text>
      )}
    </View>
  );
};
```

> `{/* comment */}` is how you write comments inside JSX.

---

## Lesson 2.7 — Rendering Lists

In Flutter: `ListView.builder(itemBuilder: ...)` 

In React Native: `FlatList` or `.map()` for simple lists.

### Using .map() (for short lists):

```jsx
const members = [
  { name: "Dipak", position: "President" },
  { name: "Raj",   position: "Member" },
];

return (
  <View>
    {members.map((member) => (
      <MemberCard
        key={member.name}          // React needs a unique "key" for each item
        name={member.name}
        position={member.position}
      />
    ))}
  </View>
);
```

### Using FlatList (for long lists, like your member list):

```jsx
import { FlatList } from 'react-native';

return (
  <FlatList
    data={members}
    keyExtractor={(item) => item.name}
    renderItem={({ item }) => (
      <MemberCard name={item.name} position={item.position} />
    )}
  />
);
```

> `FlatList` is React Native's equivalent of Flutter's `ListView.builder` — it's optimized for long lists.

---

## Practice Exercise

Build this small component in your head (or try writing it):

**Goal:** A component that:
1. Has a `members` list with 3 people
2. Shows a loading spinner for 2 seconds, then shows the list
3. Each item shows name + position

```jsx
import { useState, useEffect } from 'react';
import { View, Text, ActivityIndicator, FlatList } from 'react-native';

const MemberList = () => {
  const [isLoading, setIsLoading] = useState(true);
  const [members, setMembers] = useState([]);

  useEffect(() => {
    // Simulate a 2-second data fetch
    setTimeout(() => {
      setMembers([
        { id: "1", name: "Dipak", position: "President" },
        { id: "2", name: "Raj",   position: "Member" },
        { id: "3", name: "Amit",  position: "Secretary" },
      ]);
      setIsLoading(false);
    }, 2000);
  }, []);

  return (
    <View>
      {isLoading ? (
        <ActivityIndicator size="large" color="#3f51b5" />
      ) : (
        <FlatList
          data={members}
          keyExtractor={(item) => item.id}
          renderItem={({ item }) => (
            <View>
              <Text>{item.name}</Text>
              <Text>{item.position}</Text>
            </View>
          )}
        />
      )}
    </View>
  );
};
```

**Trace through it:**
1. Component loads → `isLoading = true`, `members = []`
2. `useEffect` runs → starts 2-second timer
3. Screen shows: `<ActivityIndicator />`
4. After 2 seconds → `setMembers([...])` and `setIsLoading(false)`
5. Screen re-renders → shows list of 3 members

---

## Quick Reference

| Flutter | React Equivalent |
|---|---|
| `StatelessWidget` | Functional component with no state |
| `StatefulWidget` | Functional component with `useState` |
| `initState()` | `useEffect(() => {}, [])` |
| `setState(() { x = y; })` | `setX(y)` |
| `ListView.builder` | `FlatList` |
| Constructor params | Props `({ name, role })` |
| `? Widget() : Widget()` | `? <Component /> : <Component />` |

---

## Next Step

Once the practice exercise makes sense, move on to:

**[Step 3 — React Native & Expo Basics](./step3_react_native_expo.md)**
