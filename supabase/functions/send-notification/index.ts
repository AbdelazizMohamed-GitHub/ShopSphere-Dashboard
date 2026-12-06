import { JWT } from "npm:google-auth-library@9";

const sa = JSON.parse(Deno.env.get("FIREBASE_SERVICE_ACCOUNT")!);

const cors = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: cors });

  try {
    const { token, title, body, imageUrl, productId } = await req.json();

    const jwt = new JWT({
      email: sa.client_email,
      key: sa.private_key,
      scopes: ["https://www.googleapis.com/auth/firebase.messaging"],
    });
    const { token: accessToken } = await jwt.getAccessToken();

    const res = await fetch(
      `https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`,
      {
        method: "POST",
        headers: {
          "Content-Type": "application/json",
          Authorization: `Bearer ${accessToken}`,
        },
        body: JSON.stringify({
          message: {
            token,
            notification: { title, body, ...(imageUrl && { image: imageUrl }) },
            data: {
              type: "product_offer",
              ...(productId && { productId }),
              ...(imageUrl && { imageUrl }),
            },
            android: {
              notification: {
                channel_id: "high_importance_channel",
                ...(imageUrl && { image: imageUrl }),
              },
            },
          },
        }),
      },
    );

    const text = await res.text();
    return new Response(text, {
      status: res.status,
      headers: { ...cors, "Content-Type": "application/json" },
    });
  } catch (e) {
    return new Response(JSON.stringify({ error: String(e) }), {
      status: 500,
      headers: { ...cors, "Content-Type": "application/json" },
    });
  }
});