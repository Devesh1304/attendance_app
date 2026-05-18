# Deep Dive — useState

> This file expands on the short intro in `step2_react_basics.md`. Read that first.

---

## What useState actually does (mental model)

When you write this in Flutter:
```dart
class _MyScreenState extends State<MyScreen> {
  bool isLoading = true;  // variable lives inside the State object
}
```

React's equivalent is:
```jsx
const [isLoading, setIsLoading] = useState(true);
//     ^value      ^updater       ^initial value
```

React stores the value **outside** your function (in a hidden "fiber" node), so it survives re-renders. Every time you call `setIsLoading(...)`, React re-runs your component function with the new value.

---

## Rule #1 — Never mutate state directly

```jsx
// WRONG — React won't know anything changed, no re-render
isLoading = false;

// RIGHT — always use the setter
setIsLoading(false);
```

In Flutter you can do `_isLoading = false` inside `setState()`.  
In React, the setter **IS** the setState. There is no wrapper.

---

## Example 1 — Toggle (show/hide)

```jsx
const ShowHideBox = () => {
  const [isVisible, setIsVisible] = useState(false);

  return (
    <View>
      <Button
        title={isVisible ? "Hide" : "Show"}
        onPress={() => setIsVisible(!isVisible)}  // flip the boolean
      />
      {isVisible && (
        <Text>This box is now visible!</Text>
      )}
    </View>
  );
};
```

**What happens step by step:**
1. Start: `isVisible = false` → button says "Show", box is hidden
2. User taps → `setIsVisible(true)` → component re-renders
3. Now `isVisible = true` → button says "Hide", box appears
4. User taps again → `setIsVisible(false)` → back to step 1

---

## Example 2 — Counter

```jsx
const Counter = () => {
  const [count, setCount] = useState(0);

  return (
    <View>
      <Text>Count: {count}</Text>
      <Button title="+" onPress={() => setCount(count + 1)} />
      <Button title="-" onPress={() => setCount(count - 1)} />
      <Button title="Reset" onPress={() => setCount(0)} />
    </View>
  );
};
```

---

## Example 3 — Text Input (controlled input)

This is one of the most common patterns in React Native forms.

```jsx
const NameForm = () => {
  const [name, setName] = useState("");

  return (
    <View>
      <TextInput
        value={name}                          // display what's in state
        onChangeText={(text) => setName(text)} // update state on every keystroke
        placeholder="Enter your name"
      />
      <Text>Hello, {name || "stranger"}!</Text>
    </View>
  );
};
```

**Why `value={name}`?** This makes it a "controlled input". React is the source of truth, not the input box. The input always shows exactly what's in state.

---

## Example 4 — Multiple state variables

Each `useState` is independent. Name them clearly.

```jsx
const AttendanceForm = () => {
  const [memberName, setMemberName]   = useState("");
  const [isPresent, setIsPresent]     = useState(false);
  const [isSaving, setIsSaving]       = useState(false);
  const [savedMsg, setSavedMsg]       = useState("");

  const handleSave = async () => {
    setIsSaving(true);                           // show spinner
    await saveAttendanceToFirestore(memberName, isPresent);
    setIsSaving(false);                          // hide spinner
    setSavedMsg("Saved!");                        // show success
  };

  return (
    <View>
      <TextInput value={memberName} onChangeText={setMemberName} />
      <Switch value={isPresent} onValueChange={setIsPresent} />
      <Button title={isSaving ? "Saving..." : "Save"} onPress={handleSave} />
      {savedMsg ? <Text>{savedMsg}</Text> : null}
    </View>
  );
};
```

---

## Example 5 — State with an array (member list)

Arrays in state need special care. You cannot `.push()` into them directly.

```jsx
const MemberList = () => {
  const [members, setMembers] = useState(["Dipak", "Raj"]);
  const [newName, setNewName] = useState("");

  const addMember = () => {
    // WRONG: members.push(newName) — mutates existing array, no re-render
    // RIGHT: create a new array with spread
    setMembers([...members, newName]);
    setNewName("");  // clear the input
  };

  const removeMember = (nameToRemove) => {
    setMembers(members.filter((m) => m !== nameToRemove));
  };

  return (
    <View>
      <TextInput value={newName} onChangeText={setNewName} placeholder="New member" />
      <Button title="Add" onPress={addMember} />

      {members.map((member) => (
        <View key={member}>
          <Text>{member}</Text>
          <Button title="Remove" onPress={() => removeMember(member)} />
        </View>
      ))}
    </View>
  );
};
```

**The spread rule:** always give React a **new** array/object, never modify the existing one.
```jsx
// Adding:   [...existing, newItem]
// Removing: existing.filter(...)
// Updating: existing.map(item => item.id === id ? {...item, name: "New"} : item)
```

---

## Example 6 — State with an object

```jsx
const ProfileScreen = () => {
  const [user, setUser] = useState({ name: "", phone: "", role: "member" });

  const updateName = (text) => {
    // WRONG: user.name = text  (mutates object)
    // RIGHT: spread existing fields, then override the one you want
    setUser({ ...user, name: text });
  };

  const updatePhone = (text) => {
    setUser({ ...user, phone: text });
  };

  return (
    <View>
      <TextInput value={user.name}  onChangeText={updateName}  placeholder="Name" />
      <TextInput value={user.phone} onChangeText={updatePhone} placeholder="Phone" />
      <Text>Role: {user.role}</Text>
    </View>
  );
};
```

`{ ...user, name: text }` means: copy all existing fields from `user`, then set `name` to `text`.

---

## Example 7 — Functional update (when new value depends on old value)

```jsx
const Counter = () => {
  const [count, setCount] = useState(0);

  // Basic way (works for simple cases)
  const increment = () => setCount(count + 1);

  // Functional update way (safer when calling multiple times fast)
  const incrementSafe = () => setCount((prev) => prev + 1);

  return (
    <View>
      <Text>{count}</Text>
      <Button title="Increment (safe)" onPress={incrementSafe} />
    </View>
  );
};
```

Use `setCount((prev) => prev + 1)` whenever the new value depends on the previous one, especially inside loops or rapid-fire calls.

---

## Example 8 — Derived values (don't use state for these)

A common mistake is storing values that can be calculated from existing state.

```jsx
// WRONG — redundant state
const [members, setMembers]         = useState([]);
const [memberCount, setMemberCount] = useState(0);  // don't do this

// RIGHT — calculate it directly
const [members, setMembers] = useState([]);
const memberCount = members.length;  // just a variable, not state
```

If a value can be computed from state, compute it — don't store it separately.

---

## Example 9 — Attendance app: mark present/absent

A real example you'll use in this project:

```jsx
const AttendanceMarker = ({ members }) => {
  // Store which member IDs are marked present
  const [presentIds, setPresentIds] = useState([]);

  const togglePresent = (memberId) => {
    if (presentIds.includes(memberId)) {
      // already present → remove
      setPresentIds(presentIds.filter((id) => id !== memberId));
    } else {
      // not present → add
      setPresentIds([...presentIds, memberId]);
    }
  };

  return (
    <View>
      {members.map((member) => {
        const isPresent = presentIds.includes(member.id);
        return (
          <View key={member.id}>
            <Text>{member.name}</Text>
            <Button
              title={isPresent ? "Present ✓" : "Absent"}
              onPress={() => togglePresent(member.id)}
            />
          </View>
        );
      })}
      <Text>Present: {presentIds.length} / {members.length}</Text>
    </View>
  );
};
```

---

## Common mistakes checklist

| Mistake | Fix |
|---|---|
| `isLoading = false` | `setIsLoading(false)` |
| `members.push(newItem)` | `setMembers([...members, newItem])` |
| `user.name = "X"` | `setUser({ ...user, name: "X" })` |
| Storing computed values in state | Just use a variable: `const total = items.length` |
| Calling useState inside an `if` or loop | Always call at the top level of the component |

---

## Flutter → React cheat sheet (useState edition)

| Flutter | React |
|---|---|
| `bool _isLoading = true;` | `const [isLoading, setIsLoading] = useState(true);` |
| `setState(() { _isLoading = false; });` | `setIsLoading(false);` |
| `List<String> _names = [];` | `const [names, setNames] = useState([]);` |
| `_names.add("Dipak");` inside setState | `setNames([...names, "Dipak"]);` |
| `_names.remove("Dipak");` inside setState | `setNames(names.filter(n => n !== "Dipak"));` |
| `Map<String, dynamic> _user = {};` | `const [user, setUser] = useState({});` |

---

## Next step

Once useState feels natural, go back to `step2_react_basics.md` and re-read **Lesson 2.5 — useEffect**. The two hooks work together constantly: `useState` holds the data, `useEffect` fetches it.
