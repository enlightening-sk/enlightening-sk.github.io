const fs = require("fs");
const html = fs.readFileSync("index.html", "utf8");
const m = html.match(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/);
const data = JSON.parse(m[1]);
const list = data["@graph"].find((n) => n["@type"] === "ItemList");
console.log(list.numberOfItems);
for (const item of list.itemListElement) {
  console.log(item.position, item.item.name);
}
