from visualization_intelligence.examples.gallery import build

if __name__=="__main__":
    import sys
    build(sys.argv[1] if len(sys.argv)>1 else "my-analysis")
