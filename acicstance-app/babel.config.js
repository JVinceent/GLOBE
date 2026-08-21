module.exports = function (api) {
  api.cache(true);
  return {
    presets: ['babel-preset-expo'],
    // react-native-reanimated v4 moved its Babel transform into react-native-worklets;
    // this plugin must stay last in the list (Reanimated's own setup requirement).
    plugins: ['react-native-worklets/plugin'],
  };
};
