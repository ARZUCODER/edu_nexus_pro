const {onCall, HttpsError} = require("firebase-functions/v2/https");
const {GoogleGenerativeAI} = require("@google/generative-ai");
const admin = require("firebase-admin");

admin.initializeApp();

// DIQQAT: API Keyni shu yerga qo'ying!
const GEMINI_API_KEY = "SIZNING_GEMINI_API_KEYINGIZ";
const genAI = new GoogleGenerativeAI(GEMINI_API_KEY);

exports.generateQuizFromText = onCall(async (request) => {
    // 1. Auth tekshiruvi: Faqat ro'yxatdan o'tganlar uchun
    if (!request.auth) {
        throw new HttpsError('unauthenticated', 'Iltimos, avval tizimga kiring.');
    }

    // Clientdan kelgan ma'lumotlar
    const { text, difficulty, questionCount } = request.data;

    // Matn borligini tekshirish
    if (!text || text.length < 10) {
        throw new HttpsError('invalid-argument', 'Matn juda qisqa.');
    }

    try {
        // 2. Gemini Modelini chaqirish
        const model = genAI.getGenerativeModel({ model: "gemini-pro" });

        const prompt = `
        You are an educational AI assistant.
        Generate ${questionCount || 10} multiple-choice questions based on the following text.
        Difficulty level: ${difficulty || 'medium'}.

        The output must be a valid JSON object with this exact structure:
        {
          "questions": [
            {
              "questionText": "Question string here",
              "options": ["Option A", "Option B", "Option C", "Option D"],
              "correctOptionIndex": 0
            }
          ]
        }

        IMPORTANT: Return ONLY raw JSON. Do not use Markdown formatting like \`\`\`json.

        Text to analyze:
        "${text}"
        `;

        const result = await model.generateContent(prompt);
        const response = await result.response;
        const textResponse = response.text();

        // 3. JSON tozalash va parse qilish
        let cleanedJson = textResponse.replace(/```json/g, '').replace(/```/g, '').trim();
        const jsonResponse = JSON.parse(cleanedJson);

        return jsonResponse;

    } catch (error) {
        console.error("AI Xatolik:", error);
        throw new HttpsError('internal', 'AI test tuzishda xatolik yuz berdi.', error.message);
    }
});