from fastapi import FastAPI
from pydantic import BaseModel
import groq  # N'oublie pas : pip install groq

app = FastAPI()

# 1. Initialise le client au début (avec les guillemets !)
client = groq.Groq(api_key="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")

class Message(BaseModel):
    text: str

@app.post("/chat")
def chat(message: Message): # <--- La variable 'message' est définie ICI
    try:
        # 2. L'appel à l'IA doit être DANS la fonction
        completion = client.chat.completions.create(
            # Change cette ligne :
            model="llama-3.1-8b-instant",
            messages=[{"role": "user", "content": message.text}], # <--- Utilisée ici
        )

        answer = completion.choices[0].message.content
        return {"response": answer}

    except Exception as e:
        return {"response": f"Erreur : {str(e)}"}