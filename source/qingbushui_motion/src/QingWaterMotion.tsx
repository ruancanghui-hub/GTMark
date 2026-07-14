import React from 'react';
import {
  AbsoluteFill,
  Easing,
  Img,
  interpolate,
  staticFile,
  useCurrentFrame,
  useVideoConfig,
} from 'remotion';

const clamp = {
  extrapolateLeft: 'clamp' as const,
  extrapolateRight: 'clamp' as const,
};

const crystal = (name: string) => staticFile(`crystal/${name}.png`);

const ease = Easing.bezier(0.16, 1, 0.3, 1);

const assetStyle = {
  objectFit: 'contain' as const,
  filter: 'drop-shadow(0 34px 46px rgba(35,102,232,0.22))',
};

const Bubble: React.FC<{left: number; top: number; size: number; delay: number}> = ({
  left,
  top,
  size,
  delay,
}) => {
  const frame = useCurrentFrame();
  const float = interpolate(frame, [delay, delay + 90], [24, -26], clamp);
  const opacity = interpolate(frame, [delay, delay + 16, delay + 90], [0, 0.58, 0], clamp);

  return (
    <div
      style={{
        position: 'absolute',
        left,
        top,
        width: size,
        height: size,
        borderRadius: size / 2,
        opacity,
        translate: `0 ${float}px`,
        background: 'radial-gradient(circle at 30% 24%, #ffffff 0%, #9cecff 44%, #2a7cff 100%)',
        border: '2px solid rgba(255,255,255,0.72)',
      }}
    />
  );
};

const QuickCup: React.FC<{src: string; label: string; index: number}> = ({src, label, index}) => {
  const frame = useCurrentFrame();
  const start = 72 + index * 7;
  const enter = interpolate(frame, [start, start + 18], [0, 1], {
    ...clamp,
    easing: ease,
  });

  return (
    <div
      style={{
        width: 190,
        height: 218,
        borderRadius: 44,
        background: 'rgba(255,255,255,0.88)',
        boxShadow: '0 24px 58px rgba(35,102,232,0.14)',
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        opacity: enter,
        translate: `0 ${interpolate(enter, [0, 1], [34, 0])}px`,
        scale: interpolate(enter, [0, 1], [0.86, 1]),
      }}
    >
      <Img src={src} style={{...assetStyle, width: 112, height: 112, filter: 'drop-shadow(0 18px 24px rgba(35,102,232,0.18))'}} />
      <div style={{marginTop: 8, fontSize: 34, fontWeight: 900, color: '#172033'}}>{label}</div>
    </div>
  );
};

export const QingWaterMotion: React.FC = () => {
  const frame = useCurrentFrame();
  const {fps} = useVideoConfig();

  const titleIn = interpolate(frame, [0, 24], [0, 1], {
    ...clamp,
    easing: ease,
  });
  const bottleIn = interpolate(frame, [14, 52], [0, 1], {
    ...clamp,
    easing: ease,
  });
  const heroFloat = interpolate(frame, [0, fps * 5], [0, -42], clamp);
  const cardIn = interpolate(frame, [54, 82], [0, 1], {
    ...clamp,
    easing: ease,
  });
  const progress = interpolate(frame, [78, 126], [0.18, 0.72], clamp);
  const analyticsIn = interpolate(frame, [112, 142], [0, 1], {
    ...clamp,
    easing: ease,
  });

  return (
    <AbsoluteFill
      style={{
        background:
          'linear-gradient(180deg, #2f96ff 0%, #72bdff 28%, #eaf7ff 70%, #ffffff 100%)',
        fontFamily:
          'Inter, ui-sans-serif, system-ui, -apple-system, BlinkMacSystemFont, "Segoe UI", sans-serif',
        color: '#172033',
        overflow: 'hidden',
      }}
    >
      <Bubble left={132} top={478} size={68} delay={8} />
      <Bubble left={850} top={602} size={52} delay={24} />
      <Bubble left={186} top={1038} size={40} delay={42} />
      <Bubble left={780} top={1180} size={34} delay={56} />

      <div
        style={{
          position: 'absolute',
          inset: 0,
          background:
            'radial-gradient(circle at 50% 34%, rgba(255,255,255,0.72), rgba(255,255,255,0) 36%)',
        }}
      />

      <div
        style={{
          position: 'relative',
          height: '100%',
          padding: '112px 82px 96px',
          boxSizing: 'border-box',
          display: 'flex',
          flexDirection: 'column',
          alignItems: 'center',
        }}
      >
        <div
          style={{
            width: '100%',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            opacity: titleIn,
            translate: `0 ${interpolate(titleIn, [0, 1], [-26, 0])}px`,
          }}
        >
          <div style={{display: 'flex', alignItems: 'center', gap: 24}}>
            <div
              style={{
                width: 88,
                height: 88,
                borderRadius: 28,
                background: 'rgba(255,255,255,0.9)',
                boxShadow: '0 18px 44px rgba(35,102,232,0.16)',
                display: 'grid',
                placeItems: 'center',
              }}
            >
              <Img src={crystal('confirm_water_drop')} style={{width: 60, height: 60, objectFit: 'contain'}} />
            </div>
            <div>
              <div style={{color: '#ffffff', fontWeight: 900, fontSize: 60, lineHeight: 1}}>
                Qing Water
              </div>
              <div style={{color: 'rgba(255,255,255,0.82)', fontWeight: 800, fontSize: 30, marginTop: 10}}>
                Crystal Aqua 3D
              </div>
            </div>
          </div>
          <Img src={crystal('slider_handle')} style={{width: 72, height: 72, objectFit: 'contain', opacity: 0.95}} />
        </div>

        <div
          style={{
            marginTop: 78,
            width: 610,
            height: 760,
            position: 'relative',
            opacity: bottleIn,
            scale: interpolate(bottleIn, [0, 1], [0.78, 1]),
            translate: `0 ${interpolate(bottleIn, [0, 1], [70, heroFloat])}px`,
          }}
        >
          <div
            style={{
              position: 'absolute',
              left: 142,
              right: 142,
              bottom: 56,
              height: 90,
              borderRadius: '50%',
              background: 'rgba(35,102,232,0.2)',
              filter: 'blur(24px)',
            }}
          />
          <Img
            src={crystal('home_hero_bottle')}
            style={{
              ...assetStyle,
              position: 'absolute',
              inset: 0,
              width: '100%',
              height: '100%',
            }}
          />
        </div>

        <div
          style={{
            marginTop: -26,
            width: '100%',
            borderRadius: 58,
            padding: '38px 42px',
            boxSizing: 'border-box',
            background: 'rgba(255,255,255,0.9)',
            boxShadow: '0 34px 80px rgba(35,102,232,0.18)',
            opacity: cardIn,
            translate: `0 ${interpolate(cardIn, [0, 1], [54, 0])}px`,
          }}
        >
          <div style={{display: 'flex', alignItems: 'center', justifyContent: 'space-between'}}>
            <div>
              <div style={{fontSize: 48, fontWeight: 900, color: '#172033'}}>Daily goal</div>
              <div style={{fontSize: 34, fontWeight: 800, color: '#8fa0b8', marginTop: 8}}>44 / 64 oz</div>
            </div>
            <div
              style={{
                width: 180,
                height: 180,
                borderRadius: 90,
                background: `conic-gradient(#61d8ff ${progress * 360}deg, #e4eef8 0deg)`,
                display: 'grid',
                placeItems: 'center',
              }}
            >
              <div
                style={{
                  width: 132,
                  height: 132,
                  borderRadius: 66,
                  background: '#ffffff',
                  display: 'grid',
                  placeItems: 'center',
                  fontSize: 42,
                  fontWeight: 900,
                  color: '#3d95f7',
                }}
              >
                {Math.round(progress * 100)}%
              </div>
            </div>
          </div>
        </div>

        <div
          style={{
            width: '100%',
            marginTop: 36,
            display: 'grid',
            gridTemplateColumns: 'repeat(4, 1fr)',
            gap: 18,
          }}
        >
          <QuickCup src={crystal('quick_8oz')} label="8 oz" index={0} />
          <QuickCup src={crystal('quick_12oz')} label="12 oz" index={1} />
          <QuickCup src={crystal('quick_16oz')} label="16 oz" index={2} />
          <QuickCup src={crystal('quick_20oz')} label="20 oz" index={3} />
        </div>

        <div
          style={{
            position: 'absolute',
            left: 82,
            right: 82,
            bottom: 84,
            height: 210,
            borderRadius: 54,
            background: 'linear-gradient(135deg, #62cbff, #3d95f7, #2366e8)',
            boxShadow: '0 34px 82px rgba(35,102,232,0.25)',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            padding: '0 42px',
            boxSizing: 'border-box',
            opacity: analyticsIn,
            translate: `0 ${interpolate(analyticsIn, [0, 1], [62, 0])}px`,
          }}
        >
          <div>
            <div style={{fontSize: 54, fontWeight: 900, color: '#ffffff'}}>Track every sip</div>
            <div style={{fontSize: 32, fontWeight: 800, color: 'rgba(255,255,255,0.82)', marginTop: 8}}>
              Fresh insights daily
            </div>
          </div>
          <Img src={crystal('history_analytics')} style={{...assetStyle, width: 176, height: 176}} />
        </div>
      </div>
    </AbsoluteFill>
  );
};
