const { z } = require("zod");

const scheduleSchema = z.object({
  weeklySchedule: z
    .array(
      z.object({
        dayOfWeek: z.coerce.number().int().min(1).max(7),

        startTime: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/),

        endTime: z.string().regex(/^([01]\d|2[0-3]):[0-5]\d$/),
      }),
    )
    .min(1),
});

module.exports = { scheduleSchema };
