// MIT educational example. Pass the elapsed wall time in seconds per frame.
// stepSimulation receives the same integration interval at either playback rate.
export function createFixedStepLoop(stepSimulation, {
  hz = 90,
  maxFrameDt = 0.055,
  maxSubSteps = 6,
} = {}) {
  const fixedStep = 1 / hz;
  let accumulator = 0;

  return function advance(rawFrameDtSeconds, { slowMotion = false } = {}) {
    const clampedDt = Math.min(Math.max(rawFrameDtSeconds, 0), maxFrameDt);
    const timeScale = slowMotion ? 0.25 : 1.0;
    accumulator += clampedDt * timeScale;

    let subSteps = 0;
    while (accumulator >= fixedStep && subSteps < maxSubSteps) {
      stepSimulation(fixedStep);
      accumulator -= fixedStep;
      subSteps += 1;
    }

    // Drop a backlog larger than one whole step after hitting the work limit.
    if (subSteps === maxSubSteps && accumulator > fixedStep) {
      accumulator = 0;
    }
    return { subSteps, alpha: accumulator / fixedStep };
  };
}
