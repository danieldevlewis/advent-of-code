import { text } from "node:stream/consumers";

const shuffle: [string, number?][] = (await text(process.stdin))
  .trim()
  .split("\n")
  .map((v) => {
    if (v === "deal into new stack") {
      return ["reverse"];
    }
    let match: RegExpExecArray;
    if ((match = /cut (-?\d+)/.exec(v))) {
      return ["cut", Number(match[1])];
    }
    if ((match = /deal with increment (\d+)/.exec(v))) {
      return ["increment", Number(match[1])];
    }
  });

const deckLength = 10007;
let deck = Array(deckLength)
  .fill(undefined)
  .map((_, i) => i);

for (const [type, number] of shuffle) {
  switch (type) {
    case "reverse":
      deck.reverse();
      break;
    case "cut":
      deck = deck.slice(number).concat(deck.slice(0, number));
      break;
    case "increment":
      const n = [];
      let i = 0;
      while (deck.length > 0) {
        n[(i * number) % deckLength] = deck.shift();
        i += 1;
      }
      deck = n;
      break;
  }
}

console.log(deck.indexOf(2019));
