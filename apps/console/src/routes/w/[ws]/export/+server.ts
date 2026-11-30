import { error } from "@sveltejs/kit";
import type { RequestHandler } from "./$types";

/** All data of the workspace in one ZIP (B7), for its owner. */
export const GET: RequestHandler = async ({ locals, params }) => {
  const { data, response } = await locals.api.GET("/v1/w/{ws}/export", {
    params: { path: { ws: params.ws } },
    parseAs: "stream",
  });
  if (!data)
    error(response.status === 401 ? 401 : response.status === 403 ? 403 : 404);
  return new Response(data, {
    headers: {
      "Content-Type": "application/zip",
      "Content-Disposition": `attachment; filename="megajob-${params.ws}.zip"`,
      "Cache-Control": "private, no-store",
    },
  });
};
