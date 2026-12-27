import js from "@eslint/js";
import globals from "globals";
import prettier from "eslint-config-prettier/flat";

export default [
  { ignores: ["node_modules/**", "vendor/**", "app/assets/builds/**"] },
  {
    files: ["app/javascript/**/*.js"],
    ...js.configs.recommended,
    languageOptions: { sourceType: "module", globals: globals.browser },
  },
  prettier,
];
