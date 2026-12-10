import { defineRailway, project, service } from "railway/iac";

export default defineRailway(() => {
  const web = service("web", {
    env: {
      NODE_ENV: "production",
    },
  });

  return project("flowsync-ai4devs-202609-seniors-1-1", {
    resources: [web],
  });
});
