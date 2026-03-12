import { text } from "node:stream/consumers";

const deckLength = 119315717514047;

const shuffle: [string, number?][] = (await text(process.stdin))
  .trim()
  .split("\n")
  .map((v) => {
    if (v === "deal into new stack") {
      return ["reverse"];
    }
    let match: RegExpExecArray;
    if ((match = /cut (-?\d+)/.exec(v))) {
      let n = Number(match[1]);
      if (n < 0) {
        n = deckLength + n;
      }
      return ["cut", n];
    }
    if ((match = /deal with increment (\d+)/.exec(v))) {
      return ["increment", Number(match[1])];
    }
  });

let cardPosition = 2020;

let count = 0;
// while (count < 101741582076661) {
for (const [type, number] of shuffle) {
  switch (type) {
    case "reverse":
      cardPosition = deckLength - cardPosition - 1;
      break;
    case "cut":
      if (cardPosition < number) {
        cardPosition = deckLength - number + cardPosition;
      } else {
        cardPosition = cardPosition - number;
      }
      break;
    case "increment":
      cardPosition = (cardPosition * number) % deckLength;
      break;
  }
}
count += 1;
// }
console.log(cardPosition);
