import { error } from "@sveltejs/kit";
import { failed, key } from "#lib/server/forms.js";
import type { Actions, PageServerLoad } from "./$types";

/** Nástěnka (A10): the workspace's shifts of a day and unread alerts. */
export const load: PageServerLoad = async ({
  locals,
  params,
  url,
  depends,
}) => {
  depends("app:board");
  const day = url.searchParams.get("day") ?? undefined;
  const board = await locals.api.GET("/v1/w/{ws}/board", {
    params: { path: { ws: params.ws }, query: { day } },
  });
  if (!board.data) error(board.response.status === 401 ? 401 : 404);
  return { board: board.data, key: crypto.randomUUID() };
};

export const actions: Actions = {
  read: async ({ request, locals }) => {
    const f = await request.formData();
    const { error: err, response } = await locals.api.POST(
      "/v1/me/notifications/read",
      {
        params: { header: { "Idempotency-Key": key(f) } },
        body: { up_to: String(f.get("up_to")) },
      },
    );
    if (err) return failed(response, err, { form: "board" });
  },
};
