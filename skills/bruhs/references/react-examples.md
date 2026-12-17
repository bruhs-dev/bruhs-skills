# React implementation examples

### Server Components First (Next.js 13+)

Components are Server Components by default. Only add `"use client"` when you need:
- Event handlers (`onClick`, `onChange`)
- Browser APIs (`localStorage`, `window`)
- Hooks that use state (`useState`, `useReducer`)

```tsx
// ✅ Server Component (default) - fetch data directly
async function UserProfile({ userId }: { userId: string }) {
  const user = await db.users.find(userId);
  return <div>{user.name}</div>;
}

// ✅ Client Component - only when needed
"use client";
function LikeButton() {
  const [liked, setLiked] = useState(false);
  return <button onClick={() => setLiked(!liked)}>Like</button>;
}
```

### Next.js 16 — Cache Components & PPR

Next.js 16 (Q1 2026) introduces **Cache Components** built on Partial Pre-Rendering. The mental model: every page is split into a **static shell** that prerenders + a **dynamic island** that streams in. The `use cache` directive marks the cacheable parts.

```tsx
// app/products/[id]/page.tsx
import { Suspense } from "react";

export default async function Page({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  return (
    <div>
      <ProductDetails id={id} />                          {/* cached, in static shell */}
      <Suspense fallback={<Skeleton />}>
        <UserSpecific id={id} />                          {/* dynamic, streamed */}
      </Suspense>
    </div>
  );
}

async function ProductDetails({ id }: { id: string }) {
  "use cache";                                            // entire fn is cacheable
  cacheLife("hours");
  cacheTag(`product:${id}`);
  const product = await db.products.findById(id);
  return <h1>{product.name}</h1>;
}

async function UserSpecific({ id }: { id: string }) {
  // No "use cache" → dynamic, streams per request
  const session = await getSession();
  const inCart = await db.carts.has(session.userId, id);
  return inCart ? <p>In your cart</p> : <AddToCartButton id={id} />;
}
```

**Where to put `use cache`:**

- ✅ At the **leaf** — the function that fetches data, not the layout
- ✅ Combined with `cacheLife()` and `cacheTag()` for control
- ❌ At the page level — too coarse; nothing dynamic can render

**Cache lifetimes** (`cacheLife("seconds" | "minutes" | "hours" | "days" | custom)`) are budget hints — Next.js may keep them longer if memory allows.

**Invalidation** via `revalidateTag("product:42")` from a Server Action:

```tsx
"use server";
export async function updateProduct(id: string, data: ProductInput) {
  await db.products.update(id, data);
  revalidateTag(`product:${id}`);   // every cached fn with this tag is invalidated
}
```

### Server Actions (stable since 15)

```tsx
// actions.ts
"use server";
import { z } from "zod";

const Schema = z.object({
  email: z.string().email(),
  name: z.string().min(1),
});

export async function updateProfile(formData: FormData) {
  const session = await requireSession();
  const parsed = Schema.parse(Object.fromEntries(formData));
  await db.users.update(session.userId, parsed);
  revalidateTag(`user:${session.userId}`);
  return { ok: true };
}

// component
"use client";
import { useActionState } from "react";
import { updateProfile } from "./actions";

export function ProfileForm() {
  const [state, action, pending] = useActionState(updateProfile, null);
  return (
    <form action={action}>
      <input name="name" />
      <input name="email" type="email" />
      <button disabled={pending}>{pending ? "Saving..." : "Save"}</button>
      {state?.ok && <p>Saved!</p>}
    </form>
  );
}
```

**Limits (Next.js 16.2):** server action arguments are capped at 1,000 per request to prevent abuse. If you need more, accept a single object/array argument.

### Form Handling (React 19)

```tsx
"use client";
import { useActionState } from "react";
import { useFormStatus } from "react-dom";

function SubmitButton() {
  const { pending } = useFormStatus();
  return <button disabled={pending}>{pending ? "Saving..." : "Save"}</button>;
}

function ProfileForm() {
  const [state, formAction, isPending] = useActionState(updateProfile, null);

  return (
    <form action={formAction}>
      <input name="name" />
      {state?.error && <p className="text-red-500">{state.error}</p>}
      <SubmitButton />
    </form>
  );
}

// Server Action
async function updateProfile(prevState: any, formData: FormData) {
  "use server";
  const name = formData.get("name");
  return { success: true };
}
```

### Optimistic Updates

```tsx
"use client";
function TodoList({ todos }: { todos: Todo[] }) {
  const [optimisticTodos, addOptimistic] = useOptimistic(
    todos,
    (state, newTodo: Todo) => [...state, newTodo]
  );

  async function addTodo(formData: FormData) {
    const newTodo = { id: crypto.randomUUID(), text: formData.get("text") };
    addOptimistic(newTodo);
    await createTodoOnServer(newTodo);
  }

  return (
    <form action={addTodo}>
      <input name="text" />
      <button>Add</button>
      <ul>
        {optimisticTodos.map(todo => <li key={todo.id}>{todo.text}</li>)}
      </ul>
    </form>
  );
}
```
