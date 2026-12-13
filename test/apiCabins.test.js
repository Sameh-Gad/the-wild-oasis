import assert from "node:assert/strict";
import { registerHooks } from "node:module";
import test from "node:test";

const publicUrl = (name) =>
    `https://example.test/storage/v1/object/public/cabin-images/${name}`;

// Swap only the Supabase client; exercise the actual create and update code.
const clientUrl = new URL("../src/services/supabase.js", import.meta.url).href;
const clientHook = registerHooks({
    resolve(specifier, context, nextResolve) {
        if (specifier === "./supabase") {
            return { url: clientUrl, shortCircuit: true };
        }
        return nextResolve(specifier, context);
    },
    load(url, context, nextLoad) {
        if (url === clientUrl) {
            return {
                format: "module",
                shortCircuit: true,
                source: "export default {};",
            };
        }
        return nextLoad(url, context);
    },
});
const { default: supabase } = await import(clientUrl);
const { createCabin, updateCabin } =
    await import("../src/services/apiCabins.js");
clientHook.deregister();

test("replacing a duplicate's image keeps the original image in storage", async (t) => {
    const original = {
        id: 1,
        name: "Cabin 1",
        image: publicUrl("original.jpg"),
    };
    const cabins = new Map([[original.id, original]]);
    const images = new Set(["original.jpg"]);
    const remove = t.mock.fn(async (names) => {
        for (const name of names) images.delete(name);
        return { error: null };
    });

    supabase.from = (table) => {
        assert.equal(table, "cabins");
        return {
            insert: ([fields]) => ({
                select: async () => {
                    const record = { id: 2, ...fields };
                    cabins.set(record.id, record);
                    return { data: [record], error: null };
                },
            }),
            select: () => ({
                eq: (column, id) => {
                    assert.equal(column, "id");
                    return {
                        maybeSingle: async () => ({
                            data: cabins.get(id),
                            error: null,
                        }),
                    };
                },
            }),
            update: (fields) => ({
                eq: (column, id) => {
                    assert.equal(column, "id");
                    return {
                        select: async () => {
                            const record = { ...cabins.get(id), ...fields };
                            cabins.set(id, record);
                            return { data: [record], error: null };
                        },
                    };
                },
            }),
        };
    };
    supabase.storage = {
        from: (bucket) => {
            assert.equal(bucket, "cabin-images");
            return {
                upload: async (name) => {
                    images.add(name);
                    return { error: null };
                },
                getPublicUrl: (name) => ({
                    data: { publicUrl: publicUrl(name) },
                }),
                remove,
            };
        },
    };

    const [duplicate] = await createCabin({
        name: `Copy of ${original.name}`,
        image: original.image,
    });
    assert.equal(duplicate.image, original.image);
    assert.equal(images.size, 1);

    await updateCabin({
        id: duplicate.id,
        image: new File(["replacement"], "replacement.png", {
            type: "image/png",
        }),
    });

    assert.equal(cabins.get(original.id).image, original.image);
    assert.ok(images.has("original.jpg"), "the original image was deleted");
    assert.notEqual(cabins.get(duplicate.id).image, original.image);
    assert.equal(images.size, 2);
    assert.equal(remove.mock.callCount(), 0);
});
