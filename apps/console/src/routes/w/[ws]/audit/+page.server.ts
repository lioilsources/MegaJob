import { error } from "@sveltejs/kit";
import type { PageServerLoad } from "./$types";

/** Who changed what and why (A12), newest first; one entity or all. */
export const load: PageServerLoad = async ({ locals, params, url }) => {
  const entity_id = url.searchParams.get("entity_id") ?? undefined;
  const before = url.searchParams.get("before") ?? undefined;
  const res = await locals.api.GET("/v1/w/{ws}/audit", {
    params: { path: { ws: params.ws }, query: { entity_id, before } },
  });
  if (!res.data)
    error(
      res.response.status === 401
        ? 401
        : res.response.status === 403
          ? 403
          : 404,
    );
  return { events: res.data, entity_id };
};
