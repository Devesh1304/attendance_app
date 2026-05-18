# Step 1 — JavaScript Foundations

> These are the most important concepts you'll use every day in React/Expo.

---

## Lesson 1.1 — Arrow Functions

**Old way:**
```js
function greet(name) {
  return "Hello " + name;
}
```

**New way (arrow function):**
```js
const greet = (name) => {
  return "Hello " + name;
}

// Even shorter (single line):
const greet = (name) => "Hello " + name;
```

> Both do the same thing. React uses arrow functions everywhere.

---

## Lesson 1.2 — Template Literals

**Old way:**
```js
const name = "Dipak";
console.log("Hello " + name + ", welcome!");
```

**New way (backticks):**
```js
const name = "Dipak";
console.log(`Hello ${name}, welcome!`);
```

---

## Lesson 1.3 — Destructuring

Instead of:
```js
const member = { name: "Dipak", phone: "9999999999", position: "President" };

const name = member.name;
const phone = member.phone;
```

You write:
```js
const { name, phone, position } = member;
console.log(name);     // "Dipak"
console.log(phone);    // "9999999999"
```

Also works with arrays:
```js
const colors = ["red", "green", "blue"];
const [first, second] = colors;
console.log(first);   // "red"
console.log(second);  // "green"
```

---

## Lesson 1.4 — Array Methods *(Most important for React)*

Say you have your members list:
```js
const members = [
  { name: "Dipak", position: "President", phone: "9999" },
  { name: "Raj", position: "Member", phone: "8888" },
  { name: "Amit", position: "Secretary", phone: "7777" },
];
```

### `.map()` — Transform every item
```js
// Get just the names
const names = members.map((member) => member.name);
// ["Dipak", "Raj", "Amit"]
```

### `.filter()` — Keep only matching items
```js
// Get only committee (not regular members)
const committee = members.filter((member) => member.position !== "Member");
// [{ name: "Dipak"... }, { name: "Amit"... }]
```

### `.find()` — Get one matching item
```js
const president = members.find((member) => member.position === "President");
// { name: "Dipak", position: "President", phone: "9999" }
```

---

## Lesson 1.5 — Spread Operator

```js
const oldMembers = ["Dipak", "Raj"];
const newMembers = [...oldMembers, "Amit"];
// ["Dipak", "Raj", "Amit"]
```

Also works with objects:
```js
const member = { name: "Dipak", phone: "9999" };
const updatedMember = { ...member, position: "President" };
// { name: "Dipak", phone: "9999", position: "President" }
```

---

## Lesson 1.6 — Async / Await

This is how you fetch data (like your Flutter app does with HTTP):

```js
// This is like your Flutter _fetchMembers() function
const fetchMembers = async () => {
  try {
    const response = await fetch("https://your-api-url.com/members");
    const data = await response.json();
    console.log(data);
  } catch (error) {
    console.log("Error:", error);
  }
}

fetchMembers();
```

> `await` means "wait for this to finish before moving on" — same idea as your Flutter `await http.get(...)`.

---

## Practice Exercise

Try this in your browser console (press **F12** → **Console** tab):

```js
const members = [
  { name: "Dipak", position: "President", phone: "9999" },
  { name: "Raj", position: "Member", phone: "8888" },
  { name: "Amit", position: "Secretary", phone: "7777" },
  { name: "Suresh", position: "Member", phone: "6666" },
];

// Challenge 1: Get only names using .map()
const names = members.map((m) => m.name);
console.log(names);

// Challenge 2: Filter out regular Members (like your Flutter dashboard does)
const committee = members.filter((m) => m.position !== "Member");
console.log(committee);

// Challenge 3: Find the Secretary
const secretary = members.find((m) => m.position === "Secretary");
console.log(`Secretary is: ${secretary.name}`);
```

### Expected Output
```
["Dipak", "Raj", "Amit", "Suresh"]

[
  { name: "Dipak", position: "President", phone: "9999" },
  { name: "Amit", position: "Secretary", phone: "7777" }
]

Secretary is: Amit
```

---

## Quick Reference

| Concept | Use it when... |
|---|---|
| Arrow function | Defining any function in React |
| Template literal | Combining strings with variables |
| Destructuring | Pulling values out of objects/arrays |
| `.map()` | Displaying a list of items on screen |
| `.filter()` | Showing only certain items (e.g. committee only) |
| `.find()` | Looking up one specific item |
| Spread `...` | Copying/updating arrays or objects |
| async/await | Fetching data from Firebase or any API |

---

## Next Step

Once you're comfortable with the practice exercise above, move on to:

**[Step 2 — React Basics](./step2_react_basics.md)**
