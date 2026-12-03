export const onRequest: PagesFunction<{ API: Fetcher }> = async ({ request, env }) => {
  return env.API.fetch(request);
};
