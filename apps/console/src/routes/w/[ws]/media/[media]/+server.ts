import { error } from "@sveltejs/kit";
import type { RequestHandler } from "./$types";

/** A photo of the workspace, fetched with the session token on the server. */
export const GET: RequestHandler = async ({ locals, params }) => {
  const { data, response } = await locals.api.GET(
    "/v1/w/{ws}/media/{media}/content",
    {
      params: { path: { ws: params.ws, media: params.media } },
      parseAs: "arrayBuffer",
    },
  );
  if (!data) error(response.status === 401 ? 401 : 404);
  return new Response(data, {
    headers: {
      "Content-Type": "image/jpeg",
      "Cache-Control": "private, max-age=3600",
      "X-Content-Type-Options": "nosniff",
    },
  });
};
