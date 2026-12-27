import { copyFile } from "node:fs/promises";

await copyFile(".output/public/_shell.html", ".output/public/index.html");
